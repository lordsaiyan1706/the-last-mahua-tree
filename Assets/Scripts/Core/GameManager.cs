using System;
using System.Collections;
using MahuaTree.Audio;
using MahuaTree.CameraSystem;
using MahuaTree.Gameplay;
using MahuaTree.SaveSystem;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace MahuaTree.Core
{
    /// <summary>
    /// Persistent game-wide state: progress, settings, pause, scene transitions and respawns.
    /// Created automatically before the first scene loads, so any scene can be played
    /// directly from the editor.
    /// </summary>
    [DefaultExecutionOrder(-500)]
    public sealed class GameManager : MonoBehaviour
    {
        public static GameManager Instance { get; private set; }

        SaveService saves;
        ScreenFader fader;
        bool transitioning;
        float sessionStartTime;

        public SaveData Progress { get; private set; } = new SaveData();
        public SettingsData Settings { get; private set; } = new SettingsData();
        public bool IsPaused { get; private set; }
        public bool HasSave => saves.HasProgress;
        public bool IsTransitioning => transitioning;
        /// <summary>Set by full-screen moments (chapter complete) to stop the pause menu opening.</summary>
        public bool PauseBlocked { get; set; }

        public event Action<bool> PauseChanged;
        public event Action ProgressChanged;

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.BeforeSceneLoad)]
        static void Bootstrap()
        {
            if (Instance != null) return;
            var go = new GameObject("[GameManager]");
            DontDestroyOnLoad(go);
            go.AddComponent<GameManager>();
        }

        void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;

            Application.targetFrameRate = 60;
            Time.fixedDeltaTime = 1f / 60f; // physics at display rate; interpolation covers higher refresh rates

            saves = SaveService.CreateDefault();
            Settings = saves.LoadSettings();
            Progress = saves.LoadProgress() ?? new SaveData();
            ApplySettings();

            fader = ScreenFader.Create(transform);
            AudioManager.Create(transform);
            sessionStartTime = Time.realtimeSinceStartup;
        }

        // ------------------------------------------------------------------ Settings

        public void ApplySettings()
        {
            AudioListener.volume = Settings.masterVolume;
            CameraRig2D.ShakeEnabled = Settings.screenShake;
#if !UNITY_EDITOR
            Screen.fullScreen = Settings.fullscreen;
#endif
        }

        public void SaveSettings()
        {
            ApplySettings();
            saves.SaveSettings(Settings);
        }

        // ------------------------------------------------------------------ Flow

        public void NewGame()
        {
            saves.DeleteProgress();
            Progress = new SaveData { sceneName = SceneNames.FirstLevel, chapter = 1 };
            saves.SaveProgress(Progress);
            LoadScene(SceneNames.FirstLevel);
        }

        public void ContinueGame()
        {
            var loaded = saves.LoadProgress();
            if (loaded == null || string.IsNullOrEmpty(loaded.sceneName)) { NewGame(); return; }
            Progress = loaded;
            LoadScene(Progress.sceneName);
        }

        public void ReturnToMainMenu()
        {
            SaveNow();
            LoadScene(SceneNames.MainMenu);
        }

        public void LoadScene(string sceneName)
        {
            if (transitioning) return;
            StartCoroutine(LoadSceneRoutine(sceneName));
        }

        IEnumerator LoadSceneRoutine(string sceneName)
        {
            transitioning = true;
            yield return fader.FadeTo(1f, 0.45f);
            SetPaused(false);
            PauseBlocked = false;
            var op = SceneManager.LoadSceneAsync(sceneName);
            if (op == null)
            {
                Debug.LogError($"Scene '{sceneName}' is not in Build Settings. Run Mahua Tree ▸ Build All Content.");
                yield return fader.FadeTo(0f, 0.3f);
                transitioning = false;
                yield break;
            }
            while (!op.isDone) yield return null;
            yield return null; // let LevelContext.Start place the player
            yield return fader.FadeTo(0f, 0.6f);
            transitioning = false;
        }

        /// <summary>Called by <see cref="LevelContext"/> when a gameplay scene starts.</summary>
        public void EnterLevel(LevelContext level)
        {
            string scene = level.gameObject.scene.name;
            if (Progress.sceneName != scene)
            {
                // Entering a different scene than the save points at (new chapter, or editor play): start fresh there.
                Progress.sceneName = scene;
                Progress.checkpointId = "";
            }
            Progress.chapter = level.Chapter;
        }

        // ------------------------------------------------------------------ Pause

        public void SetPaused(bool paused)
        {
            if (IsPaused == paused) return;
            IsPaused = paused;
            Time.timeScale = paused ? 0f : 1f;
            var player = LevelContext.Current != null ? LevelContext.Current.Player : null;
            if (player != null) player.Input.ClearLatches();
            PauseChanged?.Invoke(paused);
        }

        public void TogglePause() => SetPaused(!IsPaused);

        // ------------------------------------------------------------------ Progress

        public void ReachCheckpoint(Checkpoint checkpoint)
        {
            if (Progress.checkpointId == checkpoint.Id) return;
            Progress.checkpointId = checkpoint.Id;
            LevelContext.Current?.OnCheckpointActivated(checkpoint);
            SaveNow();
        }

        public void Collect(Collectible item)
        {
            if (Progress.HasCollected(item.Id)) return;
            if (!string.IsNullOrEmpty(item.Id)) Progress.collectedIds.Add(item.Id);
            if (item.Kind == CollectibleKind.MahuaFlower) Progress.flowers++;
            else Progress.feathers++;
            ProgressChanged?.Invoke();
            // Collectibles are committed at the next checkpoint/menu save, like most platformers.
        }

        public bool IsPuzzleComplete(string puzzleId) =>
            !string.IsNullOrEmpty(puzzleId) && Progress.completedPuzzles.Contains(puzzleId);

        /// <summary>Recorded in memory now and written at the next save, like collectibles.</summary>
        public void CompletePuzzle(string puzzleId)
        {
            if (string.IsNullOrEmpty(puzzleId) || Progress.completedPuzzles.Contains(puzzleId)) return;
            Progress.completedPuzzles.Add(puzzleId);
        }

        /// <summary>Marks a chapter complete and saves immediately.</summary>
        public void CompleteChapter(int chapter)
        {
            if (!Progress.completedChapters.Contains(chapter)) Progress.completedChapters.Add(chapter);
            SaveNow();
        }

        public void SaveNow()
        {
            float now = Time.realtimeSinceStartup;
            Progress.playTimeSeconds += now - sessionStartTime;
            sessionStartTime = now;
            saves.SaveProgress(Progress);
        }

        /// <summary>Fade out, move the player to the active checkpoint, fade in.</summary>
        public void RespawnPlayer(Action onRespawned = null)
        {
            if (transitioning) return;
            StartCoroutine(RespawnRoutine(onRespawned));
        }

        IEnumerator RespawnRoutine(Action onRespawned)
        {
            var level = LevelContext.Current;
            if (level == null) yield break;
            transitioning = true;
            level.Player.SetLocked(true);
            yield return fader.FadeTo(1f, 0.3f);
            level.Player.Teleport(level.RespawnPosition());
            onRespawned?.Invoke();
            yield return new WaitForSecondsRealtime(0.15f);
            level.Player.SetLocked(false);
            yield return fader.FadeTo(0f, 0.4f);
            transitioning = false;
        }

        void OnApplicationQuit()
        {
            if (SceneManager.GetActiveScene().name != SceneNames.MainMenu && LevelContext.Current != null) SaveNow();
        }
    }
}
