using System;

namespace MidnightCheckout.Gameplay
{
    /// <summary>Owns one playthrough. Call from Unity's main thread.</summary>
    public sealed class LevelGameplay
    {
        private Tile currentTile;
        private bool processingStep;
        private bool publishingPickups;

        public LevelGameplay(LevelConfig config, Tile spawnTile)
        {
            Config = config ?? throw new ArgumentNullException(nameof(config));
            currentTile = spawnTile ?? throw new ArgumentNullException(nameof(spawnTile));
            if (!currentTile.IsWalkable)
                throw new ArgumentException("Spawn must be walkable.", nameof(spawnTile));
        }

        public LevelConfig Config { get; }
        public LevelState State { get; private set; } = LevelState.Playing;
        public bool GhostLiberated { get; private set; }
        public bool PlayerHasQuestItem { get; private set; }
        public int CurrentItemsCollected { get; private set; }
        public int CurrentSteps { get; private set; }
        public int TotalStepsTaken => CurrentSteps;

        // Tile payloads let the view remove the corresponding runtime objects.
        public event Action<Tile, GhostQuestItemType> OnQuestItemCollected;
        public event Action<Tile> OnTargetItemCollected;
        public event Action OnGhostLiberated;
        public event Action<int, LevelStats> OnLevelComplete;
        public event Action OnGameOver;

        /// <summary>Call once after Linh's movement arrives at the next cell center.</summary>
        public void OnTileStepped(Tile destination)
        {
            if (State != LevelState.Playing || processingStep || destination == null ||
                !destination.IsWalkable || !IsAdjacent(destination)) return;

            processingStep = true;
            try
            {
                currentTile = destination;
                CurrentSteps++;

                // Commit pickups before resolving contact, including when both share a tile.
                var questType = destination.QuestItem;
                bool pickedQuest = !GhostLiberated && !PlayerHasQuestItem &&
                    questType == Config.GhostQuestItemType;
                if (pickedQuest)
                {
                    PlayerHasQuestItem = true;
                    destination.RemoveQuestItem();
                }

                bool pickedTarget = destination.HasTargetItem &&
                    CurrentItemsCollected < Config.TargetItemsCount;
                if (pickedTarget)
                {
                    CurrentItemsCollected++;
                    destination.RemoveTargetItem();
                }

                bool metGhost = destination.HasGhost && !GhostLiberated;
                if (metGhost) ResolveGhostContact();

                publishingPickups = true;
                try
                {
                    if (pickedQuest)
                        OnQuestItemCollected?.Invoke(destination, questType.Value);
                    if (pickedTarget)
                        OnTargetItemCollected?.Invoke(destination);
                }
                finally
                {
                    publishingPickups = false;
                    // Ghost contact takes precedence over delivery on the same step.
                    if (metGhost) NotifyGhostContact();
                    else TryCompleteAtCheckout();
                }
            }
            finally
            {
                processingStep = false;
            }
        }

        /// <summary>Use when the moving ghost reaches a stationary player as well.</summary>
        public void OnGhostContact()
        {
            if (State != LevelState.Playing || GhostLiberated || processingStep) return;
            ResolveGhostContact();
            NotifyGhostContact();
        }

        /// <summary>Call after the liberation animation ends or is skipped.</summary>
        public void FinishLiberation()
        {
            if (State != LevelState.LiberatingGhost || publishingPickups) return;
            State = LevelState.Playing;
            TryCompleteAtCheckout();
        }

        /// <summary>Rates this run. Award stars only when OnLevelComplete is emitted.</summary>
        public int CalculateStars()
        {
            if (State == LevelState.GameOver ||
                CurrentItemsCollected != Config.TargetItemsCount) return 0;
            if (!GhostLiberated) return 1;
            return TotalStepsTaken <= Config.OptimalSteps ? 3 : 2;
        }

        private bool IsAdjacent(Tile destination)
        {
            var rows = Math.Abs((long)destination.Row - currentTile.Row);
            var columns = Math.Abs((long)destination.Column - currentTile.Column);
            return rows + columns == 1;
        }

        private void ResolveGhostContact()
        {
            if (!PlayerHasQuestItem)
            {
                State = LevelState.GameOver;
                return;
            }

            PlayerHasQuestItem = false;
            GhostLiberated = true;
            currentTile.HasGhost = false;
            State = LevelState.LiberatingGhost;
        }

        private void NotifyGhostContact()
        {
            if (State == LevelState.GameOver) OnGameOver?.Invoke();
            else if (State == LevelState.LiberatingGhost) OnGhostLiberated?.Invoke();
        }

        private void TryCompleteAtCheckout()
        {
            if (State != LevelState.Playing || !currentTile.IsCheckout ||
                CurrentItemsCollected != Config.TargetItemsCount) return;

            State = LevelState.Completed;
            var stats = new LevelStats(Config, TotalStepsTaken, CurrentItemsCollected, GhostLiberated);
            OnLevelComplete?.Invoke(CalculateStars(), stats);
        }
    }
}
