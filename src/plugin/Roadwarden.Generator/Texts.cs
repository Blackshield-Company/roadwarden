namespace Roadwarden.Generator;

internal static class Texts
{
    public const string Ambush = "Footsteps on the road behind you. Highwaymen!";
    public const string MerchantHeard = "Someone is shouting for help on the road behind you.";
    public const string MerchantThanks = "The merchant catches their breath. \"Gods, I thought that was the end of me. Here, take this. You earned it.\"\n\n(%.0f gold)";
    public const string DesertersHeard = "Someone calls out from the road behind you: \"Hold there, traveler!\"";
    public const string Deserters = "A handful of soldiers block the road, their colors torn off. Deserters, and hungry ones.\n\n\"Road toll, friend. %.0f gold and you walk on. Or don't, and we take it off your corpse.\"";
    public const string DesertersPaid = "The deserters pocket your gold and slip away into the trees.";
    public const string DesertersCowed = "The deserters trade uneasy looks, then back away into the trees.";
    public const string DesertersBluff = "They laugh in your face. Steel it is.";
    public const string NoGold = "You don't have enough gold. They draw steel.";
    public const string CourierHeard = "A faint cry for help comes from the road behind you.";
    public const string Courier = "A courier slumps against the roadside, pale and bleeding from an arrow wound.\n\n\"Bandits... they came out of the trees. Please, I can't walk like this.\"";
    public const string NoPotion = "You have no healing potion.";
    public const string NoSpell = "You don't know a healing spell.";
    public const string CourierThanks = "Color comes back to the courier's face. \"I owe you. It's not much, but the guild pays well enough. Watch yourself: they may still be out there.\"\n\n(%.0f gold)";
    // Context lines (one at most, at the moment a merchant or courier thanks you).
    public const string ContextDragons = "\"Dragons on the wing again, they say. Keep one eye on the sky out there.\"";
    public const string ContextWar = "\"Legion and Stormcloak patrols all along this road. Mind whose colors you're seen near.\"";
    public const string ContextCompanions = "\"You've the look of a Jorrvaskr sort. Tell the Companions these roads could use clearing.\"";
    public const string ContextCollege = "\"One of the College lot? Folk on this road give mages a wide berth.\"";
    public const string Pursuers = "The courier's attackers have caught up!";
}
