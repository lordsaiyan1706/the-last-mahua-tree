using System.Collections;
using MahuaTree.Audio;
using MahuaTree.Core;
using MahuaTree.Player;
using MahuaTree.UI;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// End of a chapter. When the Traveller walks in: control is locked, they walk a few steps
    /// toward <see cref="lookAt"/>, a closing caption shows, the chapter is saved as complete,
    /// and the chapter-complete card appears with this scene's collectible counts.
    /// </summary>
    [RequireComponent(typeof(Collider2D))]
    public sealed class ChapterExit : MonoBehaviour
    {
        [SerializeField] int chapter = 1;
        [SerializeField] string chapterTitle = "The Fading Bloom";
        [Tooltip("Shown before the card. Placeholder writing [REVIEW].")]
        [TextArea] [SerializeField] string closingCaption = "";
        [SerializeField] float captionSeconds = 3.5f;
        [SerializeField] Transform lookAt;

        bool fired;

        void Awake() => GetComponent<Collider2D>().isTrigger = true;

        void OnTriggerEnter2D(Collider2D other)
        {
            if (fired || !other.TryGetComponent(out PlayerController player)) return;
            fired = true;
            StartCoroutine(Sequence(player));
        }

        IEnumerator Sequence(PlayerController player)
        {
            var gm = GameManager.Instance;
            gm.PauseBlocked = true;
            player.SetLocked(true);
            if (lookAt != null) player.Face(lookAt.position.x >= player.transform.position.x);

            if (!string.IsNullOrEmpty(closingCaption))
            {
                HudController.Toast(closingCaption, captionSeconds);
                yield return new WaitForSeconds(captionSeconds * 0.8f);
            }
            else
            {
                yield return new WaitForSeconds(1f);
            }

            gm.CompleteChapter(chapter);
            AudioManager.Play(Sfx.ChapterComplete);
            var level = LevelContext.Current;
            ChapterCompleteScreen.Show(chapter, chapterTitle,
                level != null ? level.FlowersFound : 0, level != null ? level.FlowerTotal : 0,
                level != null ? level.FeathersFound : 0, level != null ? level.FeatherTotal : 0,
                () =>
                {
                    string next = SceneNames.AfterChapter(chapter);
                    gm.LoadScene(string.IsNullOrEmpty(next) ? SceneNames.MainMenu : next);
                });
        }

#if UNITY_EDITOR
        public void EditorSetup(int chapterNumber, string title, string caption, Transform focus)
        {
            chapter = chapterNumber; chapterTitle = title; closingCaption = caption; lookAt = focus;
        }
#endif
    }
}
