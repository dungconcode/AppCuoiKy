using System.Collections;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace MidnightCheckout.UI
{
    // Attach to the selectable card and assign a decorative, transparent cyan border.
    public sealed class ShiftCardGlow : MonoBehaviour, IPointerEnterHandler,
        IPointerExitHandler, IPointerDownHandler, ISelectHandler, IDeselectHandler
    {
        [SerializeField] private Graphic glow;
        private Coroutine flicker;
        private bool unlocked, reduceMotion, hovered, selected;

        public void Configure(bool isUnlocked, bool useReducedMotion)
        {
            unlocked = isUnlocked;
            reduceMotion = useReducedMotion;
            Refresh(false);
        }

        public void OnPointerEnter(PointerEventData data) { hovered = true; Refresh(true); }
        public void OnPointerExit(PointerEventData data) { hovered = false; Refresh(false); }
        public void OnPointerDown(PointerEventData data) => Refresh(true);
        public void OnSelect(BaseEventData data) { selected = true; Refresh(true); }
        public void OnDeselect(BaseEventData data) { selected = false; Refresh(false); }

        private void Refresh(bool pulse)
        {
            if (flicker != null) StopCoroutine(flicker);
            flicker = null;
            if (glow == null) return;
            glow.raycastTarget = false;
            SetAlpha(unlocked && (hovered || selected) ? .53f : 0);
            if (unlocked && pulse && !reduceMotion && isActiveAndEnabled)
                flicker = StartCoroutine(Flicker());
        }

        private IEnumerator Flicker()
        {
            const float duration = .22f;
            for (float elapsed = 0; elapsed < duration; elapsed += Time.unscaledDeltaTime)
            {
                float alpha = .47f + .31f * Mathf.Abs(Mathf.Sin(elapsed * 57));
                SetAlpha(alpha);
                yield return null;
            }
            SetAlpha(hovered || selected ? .53f : 0);
            flicker = null;
        }

        private void SetAlpha(float value)
        {
            if (glow == null) return;
            var color = glow.color;
            color.a = value;
            glow.color = color;
        }

        private void OnDisable()
        {
            hovered = selected = false;
            if (flicker != null) StopCoroutine(flicker);
            flicker = null;
            SetAlpha(0);
        }
    }
}
