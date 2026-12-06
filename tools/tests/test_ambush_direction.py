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

    side_matches = re.findall(
        r"(?m)^(Int|Float) Property (SIDE_[A-Z_]+) = (-?\d+(?:\.\d+)?) AutoReadOnly[ \t]*$",
        source,
    )
    side = {
        name: int(value) if kind == "Int" else float(value)
        for kind, name, value in side_matches
    }
    expected_side = {
        "SIDE_TRIES": 4,
        "SIDE_SETTLE": 0.5,
        "SIDE_REST_WAIT": 0.2,
        "SIDE_MAX_DROP": 250.0,
        "SIDE_MAX_RISE": 250.0,
        "SIDE_MAX_DRIFT": 150.0,
        "SIDE_REST_DELTA": 8.0,
        "SIDE_JITTER": 30.0,
        "SIDE_LIFT": 100.0,
    }
    require(side == expected_side, f"unexpected SIDE_* constants: {side}")
    side_types = {name: kind for kind, name, _ in side_matches}
    expected_side_types = {name: "Float" for name in expected_side}
    expected_side_types["SIDE_TRIES"] = "Int"
    require(side_types == expected_side_types, f"unexpected SIDE_* property types: {side_types}")
    print("PASS: extracted all nine SIDE_* constants with their required values")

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

    _, sector_center_body = extract_function(source, "SectorCenter")
    center_lines = [line.strip() for line in sector_center_body.splitlines() if line.strip()]
    require(
        center_lines
        == [
            "If aiSector == SECTOR_BEHIND",
            "Return 180.0",
            "ElseIf aiSector == SECTOR_LEFT",
            "Return -90.0",
            "Else",
            "Return 90.0",
            "EndIf",
        ],
        "SectorCenter must be the required simple If/ElseIf/Else chain",
    )
    center_values = [
        float(line.split()[1]) for line in center_lines if line.startswith("Return ")
    ]
    require(center_values == [180.0, -90.0, 90.0], "SectorCenter literal returns changed")
    centers = dict(zip(("SECTOR_BEHIND", "SECTOR_LEFT", "SECTOR_RIGHT"), center_values))
    require(
        centers == {"SECTOR_BEHIND": 180.0, "SECTOR_LEFT": -90.0, "SECTOR_RIGHT": 90.0},
        f"unexpected sector centers: {centers}",
    )
    jitter_limit = side["SIDE_JITTER"]
    require(float(jitter_limit).is_integer(), "SIDE_JITTER must be whole degrees for the sweep")
    for name in ("SECTOR_BEHIND", "SECTOR_LEFT", "SECTOR_RIGHT"):
        for jitter in range(-int(jitter_limit), int(jitter_limit) + 1):
            relative = (centers[name] + jitter + 180.0) % 360.0 - 180.0
            require(
                in_sector(sectors[name], relative),
                f"{name} rejected center {centers[name]} with jitter {jitter} (angle {relative})",
            )
    print("PASS: every sector center and 1-degree jitter offset lands in its rolled sector")

    _, side_probe_body = extract_function(source, "SideProbeOk")
    probe_lines = [line.strip() for line in side_probe_body.splitlines() if line.strip()]
    require(
        len(probe_lines) == 1 and probe_lines[0].startswith("Return "),
        "SideProbeOk must have exactly one non-blank Return line",
    )
    side_probe_expression = probe_lines[0][len("Return "):].strip()
    side_probe_expression = side_probe_expression.replace("&&", " and ").replace("||", " or ")
    side_probe_expression = re.sub(r"!(?!=)", " not ", side_probe_expression)

    def side_probe_ok(**values):
        names = dict(side)
        names.update(values)
        return bool(eval(side_probe_expression, {"__builtins__": {}}, names))

    baseline = {
        "afDz": 0.0,
        "afDrift": 0.0,
        "abLoaded": True,
        "abLOS": True,
        "afRestDelta": 0.0,
    }
    require(side_probe_ok(**baseline), "SideProbeOk rejected its passing baseline")
    failing_cases = (
        ("no LOS", {"abLOS": False}),
        ("not loaded", {"abLoaded": False}),
        ("drop too large", {"afDz": -side["SIDE_MAX_DROP"] - 1.0}),
        ("rise too large", {"afDz": side["SIDE_MAX_RISE"] + 1.0}),
        ("drift too large", {"afDrift": side["SIDE_MAX_DRIFT"] + 1.0}),
        ("not at rest", {"afRestDelta": side["SIDE_REST_DELTA"] + 1.0}),
    )
    for label, changes in failing_cases:
        values = dict(baseline)
        values.update(changes)
        require(not side_probe_ok(**values), f"SideProbeOk passed with {label}")
    print("PASS: the real SideProbeOk expression passes baseline and rejects each single failure")

    boundary_cases = (
        {"afDz": -side["SIDE_MAX_DROP"]},
        {"afDz": side["SIDE_MAX_RISE"]},
        {"afDrift": side["SIDE_MAX_DRIFT"]},
        {"afRestDelta": side["SIDE_REST_DELTA"]},
        {
            "afDz": -side["SIDE_MAX_DROP"],
            "afDrift": side["SIDE_MAX_DRIFT"],
            "afRestDelta": side["SIDE_REST_DELTA"],
        },
        {
            "afDz": side["SIDE_MAX_RISE"],
            "afDrift": side["SIDE_MAX_DRIFT"],
            "afRestDelta": side["SIDE_REST_DELTA"],
        },
    )
    for changes in boundary_cases:
        values = dict(baseline)
        values.update(changes)
        require(side_probe_ok(**values), f"SideProbeOk rejected exact boundaries: {changes}")
    print("PASS: SideProbeOk accepts both height limits and the drift/rest boundaries")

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

    side_function, side_body = extract_function(source, "PickSideSpot")
    require(
        side_function.startswith("ObjectReference Function PickSideSpot(Actor player)"),
        "PickSideSpot signature does not match",
    )
    require(
        re.search(r"\bWhile[ \t]+tries[ \t]*<[ \t]*SIDE_TRIES\b", side_body),
        "PickSideSpot lacks its bounded While tries < SIDE_TRIES loop",
    )
    require(side_body.count("While ") == 1, "PickSideSpot must have only its bounded retry loop")
    why_positions = [match.start() for match in re.finditer(r"WhyNotSpot\(sideSpot\)", side_body)]
    require(len(why_positions) >= 2, "PickSideSpot lacks pre-filter and final-gate WhyNotSpot calls")
    first_probe = side_body.index("PlaceActorAtMe(")
    require(why_positions[0] < first_probe, "the first probe precedes the WhyNotSpot pre-filter")
    final_why = why_positions[-1]
    final_set = side_body.rfind("sideSpot.SetPosition(")
    last_remove = side_body.rfind("RemoveActor(probe)")
    require(final_set >= 0 and last_remove >= 0, "final gate lacks SetPosition or probe removal")
    require(
        final_set < last_remove < final_why,
        "final gate must set the measured point, remove the probe, then call WhyNotSpot",
    )
    require(
        side_body.index("SideProbeOk(") < final_why,
        "SideProbeOk must run before the final-gate WhyNotSpot",
    )
    require("probe.HasLOS(player)" in side_body, "the probe actor must perform the LOS ray")
    require("player.HasLOS" not in side_body, "PickSideSpot must not use camera-clipped player LOS")
    require(
        side_body.count("RemoveActor(probe)") >= 3,
        "abort, probe rejection and final gate must all remove the probe",
    )
    require(
        side_body.count("Return sideSpot") == 1
        and side_body.index("Return sideSpot") > final_why,
        "Return sideSpot must occur only after the final WhyNotSpot check",
    )
    require(
        re.search(r"ReleaseSideSpot\(\)[ \t]*\n[ \t]*Return None[ \t]*\s*$", side_body),
        "the exhausted-retry failure return must call ReleaseSideSpot",
    )
    abort = "If player.IsInCombat() || !IsRoadside(player)"
    require(abort in side_body, "PickSideSpot lacks the combat/roadside abort")
    abort_pos = side_body.index(abort)
    abort_remove = side_body.index("RemoveActor(probe)", abort_pos)
    abort_release = side_body.index("ReleaseSideSpot()", abort_pos)
    abort_return = side_body.index("Return None", abort_pos)
    require(
        abort_remove < abort_release < abort_return,
        "the combat/roadside abort must remove its probe and release the marker before returning",
    )
    print("PASS: PickSideSpot enforces probe ordering, final gate, cleanup and abort checks")

    _, try_start_body = extract_function(source, "TryStart")
    ambush_match = re.search(
        r"(?ms)^\tElseIf kind == ENC_AMBUSH[ \t]*\n(.*?)^\tElse[ \t]*$",
        try_start_body,
    )
    require(ambush_match, "could not isolate TryStart's ENC_AMBUSH branch")
    ambush = ambush_match.group(1)
    side_pick = "spot = PickSideSpot(player)"
    require(ambush.count(side_pick) == 1, "ENC_AMBUSH must call PickSideSpot exactly once")
    require(
        ambush.lstrip().startswith(side_pick),
        "ENC_AMBUSH must try PickSideSpot before any marker fallback work",
    )
    require(
        'DebugLog("side spawn")' in ambush
        and 'DebugLog("side failed, marker fallback")' in ambush,
        "ENC_AMBUSH must log the validated-side and marker-fallback paths",
    )
    require(
        ambush.index('DebugLog("side failed, marker fallback")')
        < ambush.index("Utility.RandomInt(0, 2)"),
        "the original sector roll must remain inside the side-failure fallback",
    )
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

    _, clear_actors_body = extract_function(source, "ClearActors")
    require(
        "sideSpot" not in clear_actors_body and "ReleaseSideSpot" not in clear_actors_body,
        "ClearActors must not delete a fresh side spot before StartEncounter sets its anchor",
    )
    _, end_encounter_body = extract_function(source, "EndEncounter")
    require(
        end_encounter_body.count("ReleaseSideSpot()") == 1,
        "EndEncounter must call ReleaseSideSpot exactly once",
    )
    require(
        end_encounter_body.index("anchor = None") < end_encounter_body.index("ReleaseSideSpot()"),
        "EndEncounter must clear anchor before releasing the temporary side marker",
    )
    print("PASS: ClearActors preserves fresh side markers and EndEncounter releases them")

    forbidden = ("GetWaterLevel", "IsSwimming", "MoveToNearestNavmeshLocation", "PO3_", "SKSE")
    papyrus_root = ROOT / "src" / "papyrus"
    for path in sorted(p for p in papyrus_root.rglob("*") if p.is_file()):
        script_source = path.read_text(encoding="utf-8")
        for token in forbidden:
            require(token not in script_source, f"{path.relative_to(ROOT)} contains forbidden {token}")
    print("PASS: no forbidden SKSE/PO3-only query strings occur in src/papyrus")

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
