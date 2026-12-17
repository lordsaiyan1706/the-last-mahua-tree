using MahuaTree.Audio;
using MahuaTree.Core;
using UnityEngine;

namespace MahuaTree.Wildlife
{
    /// <summary>
    /// A grazing animal on a background plane (no collision) that lifts its head when the
    /// Traveller comes near and bolts away when they get close, then fades into the trees.
    /// Supports Chapter 1's beat "animals are leaving". Reappears when the scene reloads.
    /// </summary>
    public sealed class FleeingAnimal : MonoBehaviour
    {
        [SerializeField] SpriteRenderer body;
        [SerializeField] Sprite[] grazeFrames = new Sprite[0];
        [SerializeField] Sprite alertSprite;
        [SerializeField] Sprite[] runFrames = new Sprite[0];
        [SerializeField] float grazeFps = 3f;
        [SerializeField] float runFps = 12f;
        [Tooltip("Head comes up inside this horizontal distance.")] public float alertDistance = 10f;
        [Tooltip("Bolts inside this horizontal distance.")] public float fleeDistance = 6f;
        public float fleeSpeed = 8f;
        [Tooltip("How far it runs before it is gone.")] public float runLength = 16f;
        [Tooltip("Sprites face right. Set to flee only this way (0 = away from the Traveller).")]
        public float fixedDirection;

        enum State { Grazing, Alert, Fleeing, Gone }
        State state;
        float timer;
        float direction = 1f;
        float travelled;
        float phase;

        void Awake()
        {
            if (body == null) body = GetComponentInChildren<SpriteRenderer>();
            phase = Random.value * 10f;
        }

        void Update()
        {
            var level = LevelContext.Current;
            if (level == null || level.Player == null || state == State.Gone) return;
            float dx = transform.position.x - level.Player.transform.position.x;
            float distance = Mathf.Abs(dx);
            timer += Time.deltaTime;

            switch (state)
            {
                case State.Grazing:
                    SetFrame(grazeFrames, grazeFps, timer + phase);
                    if (distance < alertDistance) { state = State.Alert; timer = 0f; }
                    break;
                case State.Alert:
                    if (alertSprite != null) body.sprite = alertSprite;
                    if (distance < fleeDistance) StartFleeing(dx);
                    else if (distance > alertDistance * 1.3f && timer > 1.5f) { state = State.Grazing; timer = 0f; }
                    break;
                case State.Fleeing:
                    SetFrame(runFrames, runFps, timer);
                    float step = fleeSpeed * Mathf.Min(1f, timer * 3f) * Time.deltaTime; // quick burst of acceleration
                    transform.position += new Vector3(direction * step, 0f, 0f);
                    travelled += step;
                    float fade = 1f - Mathf.InverseLerp(runLength * 0.6f, runLength, travelled);
                    body.color = new Color(1f, 1f, 1f, fade);
                    if (travelled >= runLength) { state = State.Gone; gameObject.SetActive(false); }
                    break;
            }
        }

        void StartFleeing(float dxFromPlayer)
        {
            state = State.Fleeing;
            timer = 0f;
            direction = fixedDirection != 0f ? Mathf.Sign(fixedDirection) : Mathf.Sign(dxFromPlayer == 0f ? 1f : dxFromPlayer);
            body.flipX = direction < 0f;
            AudioManager.Play(Sfx.DeerFlee, transform.position);
        }

        void SetFrame(Sprite[] frames, float fps, float time)
        {
            if (frames == null || frames.Length == 0) return;
            body.sprite = frames[Mathf.FloorToInt(time * fps) % frames.Length];
        }

#if UNITY_EDITOR
        public void EditorSetup(SpriteRenderer renderer, Sprite[] graze, Sprite alert, Sprite[] run)
        {
            body = renderer; grazeFrames = graze; alertSprite = alert; runFrames = run;
        }
#endif
    }
}
