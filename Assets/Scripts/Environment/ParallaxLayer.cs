using UnityEngine;

namespace MahuaTree.Environment
{
    /// <summary>
    /// Moves a background/foreground layer relative to the camera.
    /// factor 0 = fixed in the world (gameplay plane), 1 = moves with the camera (infinitely far).
    /// Negative x factors are for foreground layers that sweep past faster than the world.
    /// Horizontal repetition is handled by the SpriteRenderer's Tiled draw mode.
    ///
    /// The layer is authored for a reference camera position (where the camera sits in the
    /// scene file). Using that instead of the camera's position at Start keeps layers correct
    /// even if the camera has already snapped to a saved checkpoint.
    /// </summary>
    [DefaultExecutionOrder(110)]
    public sealed class ParallaxLayer : MonoBehaviour
    {
        public Vector2 factor = new Vector2(0.5f, 0.3f);
        [SerializeField] bool hasReference;
        [SerializeField] Vector2 referenceCameraPosition;

        Transform cam;
        Vector3 startPosition;

        public void SetReference(Vector2 cameraPosition)
        {
            referenceCameraPosition = cameraPosition;
            hasReference = true;
        }

        void Awake()
        {
            startPosition = transform.position;
        }

        void Start()
        {
            var c = UnityEngine.Camera.main;
            if (c == null) { enabled = false; return; }
            cam = c.transform;
            if (!hasReference) SetReference(cam.position);
            LateUpdate();
        }

        void LateUpdate()
        {
            Vector2 delta = (Vector2)cam.position - referenceCameraPosition;
            transform.position = new Vector3(
                startPosition.x + delta.x * factor.x,
                startPosition.y + delta.y * factor.y,
                startPosition.z);
        }
    }
}
