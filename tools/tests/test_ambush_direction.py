#!/usr/bin/env python3
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PAPYRUS = ROOT / "src" / "papyrus" / "RWD_RoadScript.psc"
TEXTS = ROOT / "src" / "plugin" / "Roadwarden.Generator" / "Texts.cs"


def require(condition, message):
    if not condition:
        raise AssertionError(message)


def extract_function(source, name):
    pattern = re.compile(
        r"(?ms)^(?:[A-Za-z]+[ \t]+)?Function[ \t]+"
        + re.escape(name)
        + r"\([^\n]*\)[ \t]*\n(.*?)^EndFunction[ \t]*$"
    )
    matches = list(pattern.finditer(source))
    require(len(matches) == 1, f"expected exactly one {name} function, found {len(matches)}")
    return matches[0].group(0), matches[0].group(1)


def main():
    source = PAPYRUS.read_text(encoding="utf-8")
    require(
        re.search(
            r"(?m)^Bool Function InSector\(Int aiSector, Float afHeadingAngle\)[ \t]*$",
            source,
        ),
        "InSector signature does not match",
    )
    _, in_sector_body = extract_function(source, "InSector")
    body_lines = [line.strip() for line in in_sector_body.splitlines() if line.strip()]
    require(
        len(body_lines) == 1 and body_lines[0].startswith("Return"),
        "InSector must have exactly one non-blank body line starting with Return",
    )
    return_expression = body_lines[0][len("Return"):].strip()
    require(return_expression, "InSector Return expression is empty")

    constant_matches = re.findall(
        r"(?m)^Int Property (SECTOR_(?:BEHIND|LEFT|RIGHT)) = (-?\d+) AutoReadOnly[ \t]*$",
        source,
    )
    sectors = {name: int(value) for name, value in constant_matches}
    require(len(constant_matches) == 3 and len(sectors) == 3, "expected three SECTOR_* constants")
    require(
        sectors == {"SECTOR_BEHIND": 0, "SECTOR_LEFT": 1, "SECTOR_RIGHT": 2},
        f"unexpected sector constants: {sectors}",
    )
    print("PASS: extracted the one-line InSector body and all three SECTOR_* constants")

    python_expression = return_expression.replace("&&", " and ").replace("||", " or ")
    python_expression = re.sub(r"!(?!=)", " not ", python_expression)

    def in_sector(sector, angle):
        names = dict(sectors)
        names.update(aiSector=sector, afHeadingAngle=angle)
        return bool(eval(python_expression, {"__builtins__": {}}, names))

    for angle in range(-180, 181):
        require(in_sector(-1, angle), f"sector -1 rejected angle {angle}")
    print("PASS: sector -1 accepts every angle in the -180..180 sweep")

    truth_tables = (
        ("SECTOR_BEHIND", (180, -180, 170, -170, 136, -136), (135, -135, 0, 90, -90)),
        ("SECTOR_LEFT", (-50, -90, -135), (-45, 0, 90, 170, 180)),
        ("SECTOR_RIGHT", (50, 90, 135), (45, 0, -90, 170, -170)),
    )
    for name, accepted, rejected in truth_tables:
        sector = sectors[name]
        for angle in accepted:
            require(in_sector(sector, angle), f"{name} rejected required angle {angle}")
        for angle in rejected:
            require(not in_sector(sector, angle), f"{name} accepted forbidden angle {angle}")
        print(f"PASS: {name} matches the required truth table")

    real_sectors = [sectors[name] for name in ("SECTOR_BEHIND", "SECTOR_LEFT", "SECTOR_RIGHT")]
    for angle in range(-180, 181):
        memberships = sum(in_sector(sector, angle) for sector in real_sectors)
        require(memberships <= 1, f"angle {angle} belongs to {memberships} real sectors")
    print("PASS: no angle in the -180..180 sweep belongs to more than one real sector")

    require(
        re.search(
            r"(?m)^ObjectReference Function PickSpot\(Actor player, Float afMin, Float afMax, Int aiSector = -1\)[ \t]*$",
            source,
        ),
        "PickSpot lacks the final aiSector = -1 parameter",
    )
    _, pick_spot_body = extract_function(source, "PickSpot")
    sector_call = "InSector(aiSector, player.GetHeadingAngle(c))"
    require(sector_call in pick_spot_body, "PickSpot does not call InSector for each candidate")
    require(
        pick_spot_body.index(sector_call) < pick_spot_body.index("WhyNotSpot(c)"),
        "PickSpot must check InSector before WhyNotSpot",
    )
    distance_lines = [line for line in pick_spot_body.splitlines() if "d >= afMin" in line]
    require(
        len(distance_lines) == 1 and sector_call in distance_lines[0],
        "InSector must share the distance-test condition",
    )
    print("PASS: PickSpot defaults aiSector to -1 and filters by sector before WhyNotSpot")

    _, try_start_body = extract_function(source, "TryStart")
    ambush_match = re.search(
        r"(?ms)^\tElseIf kind == ENC_AMBUSH[ \t]*\n(.*?)^\tElse[ \t]*$",
        try_start_body,
    )
    require(ambush_match, "could not isolate TryStart's ENC_AMBUSH branch")
    ambush = ambush_match.group(1)
    require(
        re.search(r"\bInt sector = Utility\.RandomInt\(0, 2\)", ambush),
        "ENC_AMBUSH does not roll sector with Utility.RandomInt(0, 2)",
    )
    sector_pick = (
        "spot = PickSpot(player, RWD_SpawnMinDist.GetValue(), "
        "RWD_SpawnMaxDist.GetValue(), sector)"
    )
    fallback_pick = (
        "spot = PickSpot(player, RWD_SpawnMinDist.GetValue(), "
        "RWD_SpawnMaxDist.GetValue())"
    )
    require(ambush.count(sector_pick) == 1, "ENC_AMBUSH lacks its four-argument PickSpot call")
    require(ambush.count(fallback_pick) == 1, "ENC_AMBUSH lacks its three-argument fallback")
    fallback_pos = ambush.index(fallback_pick)
    require(ambush.rfind("If !spot", 0, fallback_pos) >= 0, "fallback is not guarded by If !spot")
    require(
        "DebugLog" in ambush and "sector" in ambush and "fallback=" in ambush,
        "ENC_AMBUSH must log the rolled sector and fallback use",
    )
    print("PASS: ENC_AMBUSH rolls a sector and retains its three-argument fallback")

    callers_match = re.search(
        r"(?ms)^\tIf kind == ENC_DESERTERS \|\| kind == ENC_COURIER[ \t]*\n(.*?)^\tElseIf kind == ENC_AMBUSH[ \t]*$",
        try_start_body,
    )
    require(callers_match, "could not isolate the deserters/courier branch")
    callers = callers_match.group(1)
    call_pick = "spot = PickSpot(player, RWD_CallMinDist.GetValue(), RWD_CallMaxDist.GetValue())"
    require(
        callers.count("PickSpot(") == 1 and callers.count(call_pick) == 1,
        "deserters/courier PickSpot call changed from its original three arguments",
    )
    print("PASS: deserters and courier retain the unchanged three-argument PickSpot call")

    texts_source = TEXTS.read_text(encoding="utf-8")
    expected_texts = {
        "Ambush": "Footsteps somewhere nearby. Highwaymen!",
        "MerchantHeard": "Someone is shouting for help somewhere nearby.",
        "DesertersHeard": 'Someone calls out somewhere nearby: "Hold there, traveler!"',
        "CourierHeard": "A faint cry for help comes from somewhere nearby.",
    }
    for name, expected in expected_texts.items():
        match = re.search(
            rf'(?m)^\s*public const string {name} = "((?:\\.|[^"\\])*)";[ \t]*$',
            texts_source,
        )
        require(match, f"could not parse Texts.{name}")
        actual = json.loads('"' + match.group(1) + '"')
        require(actual == expected, f"Texts.{name}: expected {expected!r}, got {actual!r}")
        require("behind" not in actual.lower(), f"Texts.{name} still contains 'behind'")
    print("PASS: all four hint constants are exact and contain no 'behind' wording")
    print("PASS: checks source logic only; the running game was not tested.")


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        sys.exit(1)
