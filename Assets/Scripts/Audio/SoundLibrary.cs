using System;
using System.Collections.Generic;
using UnityEngine;

namespace MahuaTree.Audio
{
    /// <summary>Every one-shot sound cue in the game. Append new cues at the end (values are serialized).</summary>
    public enum Sfx
    {
        Footstep, Jump, Land, Splash, CollectFlower, CollectFeather, Checkpoint, Lever, PlateDown, PlateUp,
        GateMove, BlockScrape, ShrineHum, ShrineRestore, BridgeGrow, Hurt, UiClick, BirdsScatter, DeerFlee,
        ChapterComplete,
    }

    [Serializable]
    public sealed class SfxEntry
    {
        public Sfx cue;
        [Tooltip("One is picked at random each time (avoids machine-gun repetition).")]
        public AudioClip[] clips = new AudioClip[0];
        [Range(0f, 1f)] public float volume = 0.8f;
        [Range(0f, 0.3f)] public float pitchJitter = 0.05f;
        [Tooltip("Ignore repeats closer together than this (s).")] public float minInterval = 0.04f;
    }

    /// <summary>
    /// Maps cues to clips. Lives at Resources/SoundLibrary so the auto-created
    /// <see cref="AudioManager"/> can find it without scene wiring. The builder fills it with the
    /// placeholder clips in Assets/Audio (see ASSET_REGISTER.md).
    /// </summary>
    [CreateAssetMenu(menuName = "Mahua Tree/Sound Library", fileName = "SoundLibrary")]
    public sealed class SoundLibrary : ScriptableObject
    {
        public List<SfxEntry> entries = new List<SfxEntry>();

        public SfxEntry Find(Sfx cue)
        {
            foreach (var e in entries)
                if (e.cue == cue) return e;
            return null;
        }
    }
}
