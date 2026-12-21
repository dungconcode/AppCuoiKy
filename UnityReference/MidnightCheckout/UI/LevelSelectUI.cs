using System;
using System.Collections.Generic;
using TMPro;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

namespace MidnightCheckout.UI
{
    public sealed class LevelSelectUI : MonoBehaviour
    {
        [Serializable]
        public sealed class LevelSummary
        {
            public int LevelID;
            public string Title;
            public string Destination;
            public string RecordLine;
            public bool Unlocked;
            public bool Completed;
            [Range(0, 3)] public int Stars;
        }

        [Serializable]
        private sealed class LevelCard
        {
            public Button Button;
            public Image Thumbnail;
            public TMP_Text Status;
            public TMP_Text Title;
            public TMP_Text Record;
            public TMP_Text Destination;
            public Image[] Stars = new Image[3];
            public GameObject LockedFog;
            public GameObject Chain;
            public GameObject Lock;
            public Graphic Border;
            public ShiftCardGlow ElectricGlow;
        }

        private static readonly Color Available = new Color32(115, 205, 207, 255);
        private static readonly Color Completed = new Color32(114, 164, 163, 255);
        private static readonly Color Locked = new Color32(151, 116, 87, 255);
        private static readonly Color EarnedStar = new Color32(248, 192, 110, 255);
        private static readonly Color EmptyStar = new Color32(107, 130, 138, 255);

        [SerializeField] private TMP_Text header;
        [SerializeField] private TMP_FontAsset horrorTitle;
        [SerializeField] private TMP_FontAsset mysteryBody;
        [SerializeField] private Sprite[] levelThumbnails = new Sprite[6];
        [SerializeField] private LevelCard[] levelCards = new LevelCard[6];
        [SerializeField] private Sprite starFilled;
        [SerializeField] private Sprite starOutline;
        [SerializeField] private UnityEvent<int> onLevelSelected = new UnityEvent<int>();

        private readonly List<(Button Button, UnityAction Action)> bindings =
            new List<(Button Button, UnityAction Action)>();
        private readonly Dictionary<int, LevelSummary> levels = new Dictionary<int, LevelSummary>();
        private bool reduceMotion;

        private void Awake()
        {
            // Inspector assignments win. Resources also allow a drop-in Android scene.
            if (levelThumbnails == null || levelThumbnails.Length != 6)
                Array.Resize(ref levelThumbnails, 6);
            for (int i = 0; i < levelThumbnails.Length; i++)
            {
                if (levelThumbnails[i] == null)
                    levelThumbnails[i] = Resources.Load<Sprite>($"MidnightCheckout/ShiftCards/shift_{i + 1:00}");
            }
            UpdateLevelCardsUI();
        }

        public void SetLevels(IEnumerable<LevelSummary> summaries, bool useReducedMotion = false)
        {
            levels.Clear();
            if (summaries != null)
                foreach (var level in summaries)
                    if (level != null && level.LevelID >= 1 && level.LevelID <= 6)
                        levels[level.LevelID] = level;

            reduceMotion = useReducedMotion;
            UpdateLevelCardsUI();
        }

        public void UpdateLevelCardsUI()
        {
            RemoveBindings();
            BindText(header, horrorTitle, "CHỌN CA TRỰC", Available);
            for (int i = 0; i < levelCards.Length; i++)
            {
                var card = levelCards[i];
                if (card == null) continue;

                int id = i + 1;
                bool hasLevel = levels.TryGetValue(id, out var level);
                bool unlocked = hasLevel && level.Unlocked;
                bool completed = unlocked && level.Completed;
                int stars = unlocked ? Mathf.Clamp(level.Stars, 0, 3) : 0;
                var rim = !unlocked ? Locked : completed ? Completed : Available;

                if (card.Thumbnail != null)
                    card.Thumbnail.sprite = i < levelThumbnails.Length ? levelThumbnails[i] : null;
                if (card.Border != null) card.Border.color = rim;
                if (card.ElectricGlow != null) card.ElectricGlow.Configure(unlocked, reduceMotion);

                SetVisible(card.LockedFog, !unlocked);
                SetVisible(card.Chain, !unlocked);
                SetVisible(card.Lock, !unlocked);

                var status = !unlocked ? "KHÓA" : completed ? "ĐÃ HOÀN THÀNH" : "ĐÃ MỞ";
                BindText(card.Status, mysteryBody, $"CA {id:00} / {status}", rim);
                BindText(card.Title, horrorTitle, hasLevel ? level.Title : string.Empty,
                    new Color32(229, 240, 239, 255));
                var record = !unlocked
                    ? (id == 1 ? "Ca chưa mở" : $"Hoàn thành ca {id - 1} để mở")
                    : string.IsNullOrWhiteSpace(level.RecordLine) ? "Chưa có kỷ lục" : level.RecordLine;
                var muted = new Color32(171, 187, 188, 255);
                BindText(card.Record, mysteryBody, record, muted);
                BindText(card.Destination, mysteryBody, hasLevel ? level.Destination : string.Empty, muted);

                if (card.Stars != null)
                {
                    for (int j = 0; j < card.Stars.Length; j++)
                    {
                        var star = card.Stars[j];
                        if (star == null) continue;
                        star.gameObject.SetActive(unlocked && j < 3);
                        star.sprite = j < stars ? starFilled : starOutline;
                        star.color = j < stars ? EarnedStar : EmptyStar;
                    }
                }
                if (card.Button == null) continue;
                card.Button.interactable = unlocked;
                if (!unlocked) continue;

                UnityAction select = () =>
                {
                    if (levels.TryGetValue(id, out var current) && current.Unlocked)
                        onLevelSelected.Invoke(id);
                };
                card.Button.onClick.AddListener(select);
                bindings.Add((card.Button, select));
            }
        }

        private static void BindText(TMP_Text view, TMP_FontAsset font, string value, Color color)
        {
            if (view == null) return;
            if (font != null) view.font = font;
            view.text = value;
            view.color = color;
        }

        private static void SetVisible(GameObject view, bool value)
        {
            if (view != null) view.SetActive(value);
        }

        private void RemoveBindings()
        {
            foreach (var binding in bindings)
                if (binding.Button != null) binding.Button.onClick.RemoveListener(binding.Action);
            bindings.Clear();
        }

        private void OnDestroy() => RemoveBindings();
    }
}
