using System;

namespace MidnightCheckout.Gameplay
{
    public enum GhostQuestItemType
    {
        LIGHTER, WATER_BOTTLE, TOWEL, RAINCOAT, NOODLES, KEY
    }

    public enum LevelState
    {
        Playing, LiberatingGhost, Completed, GameOver
    }

    public sealed class LevelConfig
    {
        public LevelConfig(int levelID, string levelName, int targetItemsCount,
            int optimalSteps, string ghostQuestItemName, GhostQuestItemType ghostQuestItemType)
        {
            if (levelID <= 0) throw new ArgumentOutOfRangeException(nameof(levelID));
            if (targetItemsCount < 1) throw new ArgumentOutOfRangeException(nameof(targetItemsCount));
            if (optimalSteps < 1) throw new ArgumentOutOfRangeException(nameof(optimalSteps));
            if (string.IsNullOrWhiteSpace(levelName))
                throw new ArgumentException("A level name is required.", nameof(levelName));
            if (string.IsNullOrWhiteSpace(ghostQuestItemName))
                throw new ArgumentException("A quest item name is required.", nameof(ghostQuestItemName));
            if (!Enum.IsDefined(typeof(GhostQuestItemType), ghostQuestItemType))
                throw new ArgumentOutOfRangeException(nameof(ghostQuestItemType));

            LevelID = levelID;
            LevelName = levelName;
            TargetItemsCount = targetItemsCount;
            OptimalSteps = optimalSteps;
            GhostQuestItemName = ghostQuestItemName;
            GhostQuestItemType = ghostQuestItemType;
        }

        public int LevelID { get; }
        public string LevelName { get; }
        public int TargetItemsCount { get; }
        public int OptimalSteps { get; }
        public string GhostQuestItemName { get; }
        public GhostQuestItemType GhostQuestItemType { get; }
    }

    // A runtime cell. Build fresh cells when restarting a level.
    public sealed class Tile
    {
        public Tile(int row, int column, bool isWalkable = true,
            bool hasTargetItem = false, GhostQuestItemType? questItem = null,
            bool isCheckout = false)
        {
            Row = row;
            Column = column;
            IsWalkable = isWalkable;
            HasTargetItem = hasTargetItem;
            QuestItem = questItem;
            IsCheckout = isCheckout;
        }

        public int Row { get; }
        public int Column { get; }
        public bool IsWalkable { get; }
        public bool IsCheckout { get; }
        public bool HasTargetItem { get; private set; }
        public GhostQuestItemType? QuestItem { get; private set; }

        // Set by the ghost controller when the ghost enters or leaves this cell.
        public bool HasGhost { get; set; }

        internal void RemoveTargetItem() { HasTargetItem = false; }
        internal void RemoveQuestItem() { QuestItem = null; }
    }

    public sealed class LevelStats
    {
        internal LevelStats(LevelConfig config, int steps, int collected, bool liberated)
        {
            LevelID = config.LevelID;
            LevelName = config.LevelName;
            TargetItemsCount = config.TargetItemsCount;
            OptimalSteps = config.OptimalSteps;
            CurrentItemsCollected = collected;
            TotalStepsTaken = steps;
            GhostLiberated = liberated;
        }

        public int LevelID { get; }
        public string LevelName { get; }
        public int TargetItemsCount { get; }
        public int OptimalSteps { get; }
        public int CurrentItemsCollected { get; }
        public int TotalStepsTaken { get; }
        public bool GhostLiberated { get; }
    }
}
