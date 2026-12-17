using MahuaTree.Audio;
using MahuaTree.Core;
using UnityEngine;

namespace MahuaTree.Wildlife
{
    /// <summary>
    /// A few small birds perched on a branch. They scatter up and away when the Traveller
    /// comes close (or lands nearby), and quietly return to their perches once the Traveller
    /// has moved on. Each child SpriteRenderer is one bird.
    /// </summary>
    public sealed class BirdFlock : MonoBehaviour
    {
        [SerializeField] Sprite[] perchFrames = new Sprite[0];
        [SerializeField] Sprite[] flightFrames = new Sprite[0];
        public float scatterDistance = 4.5f;
        [Tooltip("Return once the Traveller is this far away and the cooldown has passed. 0 = never return.")]
        public float returnDistance = 16f;
        public float returnCooldown = 10f;

        SpriteRenderer[] birds;
        Vector3[] perches;
        Vector2[] velocities;
        float[] delays;
        float[] perchPhase;
        bool scattered;
        float timer;

        void Awake()
        {
            birds = GetComponentsInChildren<SpriteRenderer>();
            perches = new Vector3[birds.Length];
            velocities = new Vector2[birds.Length];
            delays = new float[birds.Length];
            perchPhase = new float[birds.Length];
            for (int i = 0; i < birds.Length; i++)
            {
                perches[i] = birds[i].transform.localPosition;
                perchPhase[i] = Random.value * 20f;
            }
        }

        void Update()
        {
            var level = LevelContext.Current;
            if (level == null || level.Player == null) return;
            Vector2 toBirds = (Vector2)transform.position - (Vector2)level.Player.transform.position;
            timer += Time.deltaTime;

            if (!scattered)
            {
                for (int i = 0; i < birds.Length; i++)
                {
                    // Mostly still, an occasional peck or hop between the two perch frames.
                    if (perchFrames.Length > 0)
                    {
                        float t = Time.time + perchPhase[i];
                        birds[i].sprite = perchFrames[(Mathf.Repeat(t, 3.1f) < 0.25f ? 1 : 0) % perchFrames.Length];
                    }
                }
                if (toBirds.magnitude < scatterDistance) Scatter(Mathf.Sign(toBirds.x == 0f ? 1f : toBirds.x));
                return;
            }

            for (int i = 0; i < birds.Length; i++)
            {
                var b = birds[i];
                if (!b.enabled) continue;
                if (timer < delays[i]) continue;
                float flying = timer - delays[i];
                velocities[i] += new Vector2(velocities[i].x * 0.4f, 2.5f) * Time.deltaTime;
                b.transform.localPosition += (Vector3)(velocities[i] * Time.deltaTime);
                if (flightFrames.Length > 0) b.sprite = flightFrames[Mathf.FloorToInt(flying * 14f + i) % flightFrames.Length];
                b.color = new Color(1f, 1f, 1f, 1f - Mathf.InverseLerp(1.2f, 2.2f, flying));
                if (flying > 2.2f) b.enabled = false;
            }

            if (returnDistance > 0f && timer > returnCooldown && toBirds.magnitude > returnDistance) Return();
        }

        void Scatter(float awayDirection)
        {
            scattered = true;
            timer = 0f;
            for (int i = 0; i < birds.Length; i++)
            {
                delays[i] = Random.Range(0f, 0.25f);
                velocities[i] = new Vector2(awayDirection * Random.Range(2.5f, 5f), Random.Range(3.5f, 6f));
                birds[i].flipX = awayDirection < 0f;
            }
            AudioManager.Play(Sfx.BirdsScatter, transform.position);
        }

        void Return()
        {
            scattered = false;
            for (int i = 0; i < birds.Length; i++)
            {
                birds[i].transform.localPosition = perches[i];
                birds[i].color = Color.white;
                birds[i].enabled = true;
            }
        }

#if UNITY_EDITOR
        public void EditorSetup(Sprite[] perch, Sprite[] flight)
        {
            perchFrames = perch; flightFrames = flight;
        }
#endif
    }
}
