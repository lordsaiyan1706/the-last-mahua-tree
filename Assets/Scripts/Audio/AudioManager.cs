using MahuaTree.Core;
using UnityEngine;

namespace MahuaTree.Audio
{
    /// <summary>
    /// Game-wide audio: pooled one-shot effects with light stereo panning from the camera, plus
    /// a crossfading ambience bed and a crossfading music channel. Created by
    /// <see cref="GameManager"/>; volumes come from the saved settings (master is applied via
    /// AudioListener.volume, music and effects here). Ambience follows the Effects volume.
    /// Missing clips are silent, so the game runs before audio exists.
    /// </summary>
    public sealed class AudioManager : MonoBehaviour
    {
        const int PoolSize = 14;
        const float PanRange = 12f;
        const float AudibleRange = 22f;

        public static AudioManager Instance { get; private set; }

        SoundLibrary library;
        AudioSource[] pool;
        int nextSource;
        readonly float[] lastPlayed = new float[64];

        Channel ambience;
        Channel music;

        /// <summary>Two sources crossfading for one looping channel.</summary>
        sealed class Channel
        {
            public AudioSource a, b;
            public float volume; // the clip's own level (0..1)
            public float fade = 1f;
            public float fadeSpeed = 1f;

            public AudioSource Current => a;
        }

        public static AudioManager Create(Transform parent)
        {
            var go = new GameObject("[Audio]");
            go.transform.SetParent(parent, false);
            return go.AddComponent<AudioManager>();
        }

        void Awake()
        {
            Instance = this;
            library = Resources.Load<SoundLibrary>("SoundLibrary");
            if (library == null) Debug.LogWarning("Mahua Tree: Resources/SoundLibrary not found; the game will be silent. Run the content builder.");

            pool = new AudioSource[PoolSize];
            for (int i = 0; i < PoolSize; i++) pool[i] = NewSource($"Sfx{i}", false);
            ambience = new Channel { a = NewSource("AmbienceA", true), b = NewSource("AmbienceB", true) };
            music = new Channel { a = NewSource("MusicA", true), b = NewSource("MusicB", true) };
            for (int i = 0; i < lastPlayed.Length; i++) lastPlayed[i] = -10f;
        }

        AudioSource NewSource(string sourceName, bool loop)
        {
            var go = new GameObject(sourceName);
            go.transform.SetParent(transform, false);
            var s = go.AddComponent<AudioSource>();
            s.playOnAwake = false;
            s.loop = loop;
            s.spatialBlend = 0f;
            s.ignoreListenerPause = false;
            return s;
        }

        static float SfxVolume => GameManager.Instance != null ? GameManager.Instance.Settings.sfxVolume : 1f;
        static float MusicVolume => GameManager.Instance != null ? GameManager.Instance.Settings.musicVolume : 1f;

        // ------------------------------------------------------------------ One-shots

        /// <summary>Play a cue. With a position, the sound pans and fades with distance from the camera.</summary>
        public static void Play(Sfx cue, Vector2? position = null, float volumeScale = 1f)
        {
            if (Instance != null) Instance.PlayInternal(cue, position, volumeScale);
        }

        public static void Play(Sfx cue, Vector3 position, float volumeScale = 1f) => Play(cue, (Vector2)position, volumeScale);

        void PlayInternal(Sfx cue, Vector2? position, float volumeScale)
        {
            var entry = library != null ? library.Find(cue) : null;
            if (entry == null || entry.clips == null || entry.clips.Length == 0) return;

            int index = (int)cue;
            float now = Time.unscaledTime;
            if (index < lastPlayed.Length)
            {
                if (now - lastPlayed[index] < entry.minInterval) return;
                lastPlayed[index] = now;
            }

            var clip = entry.clips[Random.Range(0, entry.clips.Length)];
            if (clip == null) return;

            float pan = 0f, attenuation = 1f;
            var cam = Camera.main;
            if (position.HasValue && cam != null)
            {
                Vector2 delta = position.Value - (Vector2)cam.transform.position;
                pan = Mathf.Clamp(delta.x / PanRange, -1f, 1f) * 0.6f;
                attenuation = 1f - Mathf.InverseLerp(AudibleRange * 0.6f, AudibleRange, delta.magnitude);
                if (attenuation <= 0f) return;
            }

            var source = pool[nextSource];
            nextSource = (nextSource + 1) % pool.Length;
            source.Stop();
            source.clip = clip;
            source.volume = entry.volume * volumeScale * attenuation * SfxVolume;
            source.pitch = 1f + Random.Range(-entry.pitchJitter, entry.pitchJitter);
            source.panStereo = pan;
            source.Play();
        }

        // ------------------------------------------------------------------ Loops

        /// <summary>Crossfade the ambience bed to <paramref name="clip"/> (null fades out).</summary>
        public static void SetAmbience(AudioClip clip, float volume = 0.6f, float fadeSeconds = 2f)
        {
            if (Instance != null) Instance.Crossfade(Instance.ambience, clip, volume, fadeSeconds);
        }

        /// <summary>Crossfade the music channel to <paramref name="clip"/> (null fades out).</summary>
        public static void SetMusic(AudioClip clip, float volume = 0.7f, float fadeSeconds = 3f)
        {
            if (Instance != null) Instance.Crossfade(Instance.music, clip, volume, fadeSeconds);
        }

        void Crossfade(Channel channel, AudioClip clip, float volume, float seconds)
        {
            if (channel.a.clip == clip && channel.a.isPlaying)
            {
                channel.volume = volume;
                return;
            }
            // Swap: the old current becomes the fading-out source.
            var old = channel.a;
            channel.a = channel.b;
            channel.b = old;
            channel.a.clip = clip;
            channel.a.volume = 0f;
            if (clip != null) channel.a.Play();
            channel.volume = volume;
            channel.fade = 0f;
            channel.fadeSpeed = 1f / Mathf.Max(0.05f, seconds);
        }

        void Update()
        {
            UpdateChannel(ambience, SfxVolume);
            UpdateChannel(music, MusicVolume);
        }

        static void UpdateChannel(Channel c, float setting)
        {
            c.fade = Mathf.Min(1f, c.fade + c.fadeSpeed * Time.unscaledDeltaTime);
            c.a.volume = c.volume * setting * c.fade;
            c.b.volume = Mathf.Min(c.b.volume, c.volume * setting * (1f - c.fade));
            if (c.fade >= 1f && c.b.isPlaying) c.b.Stop();
        }
    }
}
