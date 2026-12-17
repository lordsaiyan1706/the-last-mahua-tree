using System;
using System.Collections.Generic;

namespace MahuaTree.SaveSystem
{
    /// <summary>Persistent player progress. Bump <see cref="CurrentVersion"/> and migrate when the shape changes.</summary>
    [Serializable]
    public sealed class SaveData
    {
        public const int CurrentVersion = 1;

        public int version = CurrentVersion;
        public string sceneName = "";
        public int chapter = 1;
        public string checkpointId = "";
        public int flowers;
        public int feathers;
        public List<string> collectedIds = new List<string>();
        public List<string> unlockedAbilities = new List<string>();
        public List<string> completedPuzzles = new List<string>();
        public List<int> completedChapters = new List<int>();
        public double playTimeSeconds;
        public string lastSavedUtc = "";

        public bool HasCollected(string id) => !string.IsNullOrEmpty(id) && collectedIds.Contains(id);
    }

    /// <summary>Player preferences, stored separately from progress so "New Game" keeps them.</summary>
    [Serializable]
    public sealed class SettingsData
    {
        public float masterVolume = 0.8f;
        public float musicVolume = 0.8f;
        public float sfxVolume = 0.9f;
        public bool screenShake = true;
        public bool fullscreen = true;
    }
}
