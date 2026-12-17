using System.Collections.Generic;
using UnityEngine;

namespace MahuaTree.Environment
{
    /// <summary>
    /// Solid terrain authored as a polygon (local-space points, any winding, may be concave).
    /// Generates: PolygonCollider2D, a world-UV-mapped fill mesh (seamless soil pattern)
    /// and grass edges along every upward-facing side (LineRenderer, tiled texture).
    /// Edit the points in the inspector; the mesh rebuilds in edit mode.
    /// </summary>
    [ExecuteAlways]
    [RequireComponent(typeof(MeshFilter), typeof(MeshRenderer), typeof(PolygonCollider2D))]
    public sealed class TerrainShape : MonoBehaviour
    {
        public Vector2[] points =
        {
            new Vector2(0, 0), new Vector2(8, 0), new Vector2(8, -4), new Vector2(0, -4),
        };

        [Tooltip("World units covered by one repeat of the fill texture.")]
        public float fillTextureSize = 2f;
        [Tooltip("Material for the grass edge (tiled texture). Leave empty for no grass.")]
        public Material edgeMaterial;
        public float edgeWidth = 0.75f;
        [Tooltip("Edges flatter than this (degrees from horizontal) get grass.")]
        [Range(0f, 80f)] public float maxEdgeSlope = 50f;
        [Tooltip("Offset of the grass strip's centre line from the collider surface (the moss band sits above centre).")]
        public float edgeLift = -0.1f;
        public int sortingOrder;

        Mesh mesh;
        readonly List<GameObject> edges = new List<GameObject>();

        void OnEnable() => Rebuild();

        void OnValidate()
        {
#if UNITY_EDITOR
            // Defer: creating children inside OnValidate is not allowed.
            UnityEditor.EditorApplication.delayCall += () => { if (this != null) Rebuild(); };
#endif
        }

        public void Rebuild()
        {
            if (points == null || points.Length < 3) return;

            var poly = GetComponent<PolygonCollider2D>();
            poly.pathCount = 1;
            poly.SetPath(0, points);

            BuildMesh();
            BuildEdges();
        }

        void BuildMesh()
        {
            if (mesh == null)
            {
                mesh = new Mesh { name = "TerrainShape" };
                mesh.hideFlags = HideFlags.DontSave;
            }
            mesh.Clear();

            var verts = new Vector3[points.Length];
            var uvs = new Vector2[points.Length];
            Vector2 origin = transform.position;
            for (int i = 0; i < points.Length; i++)
            {
                verts[i] = points[i];
                // World-space UVs so neighbouring shapes line up seamlessly.
                uvs[i] = (origin + points[i]) / Mathf.Max(0.01f, fillTextureSize);
            }
            mesh.vertices = verts;
            mesh.uv = uvs;
            var colors = new Color32[points.Length];
            for (int i = 0; i < colors.Length; i++) colors[i] = new Color32(255, 255, 255, 255);
            mesh.colors32 = colors;
            mesh.triangles = Triangulate(points);
            mesh.RecalculateBounds();
            GetComponent<MeshFilter>().sharedMesh = mesh;
            GetComponent<MeshRenderer>().sortingOrder = sortingOrder;
        }

        void BuildEdges()
        {
            // Remove previously generated edges.
            for (int i = transform.childCount - 1; i >= 0; i--)
            {
                var child = transform.GetChild(i);
                if (child.name.StartsWith("GrassEdge"))
                {
                    if (Application.isPlaying) Destroy(child.gameObject);
                    else DestroyImmediate(child.gameObject);
                }
            }
            edges.Clear();
            if (edgeMaterial == null) return;

            bool clockwise = SignedArea(points) < 0f;
            float minNormalY = Mathf.Cos(maxEdgeSlope * Mathf.Deg2Rad);

            // Collect runs of consecutive upward-facing edges into single lines.
            var run = new List<Vector3>();
            int n = points.Length;
            int start = FirstNonUpEdge(clockwise, minNormalY);
            for (int k = 0; k < n; k++)
            {
                int i = (start + k) % n;
                Vector2 a = points[i], b = points[(i + 1) % n];
                bool up = EdgeNormal(a, b, clockwise).y >= minNormalY;
                if (up)
                {
                    if (run.Count == 0) run.Add(a);
                    run.Add(b);
                }
                else if (run.Count > 0)
                {
                    CreateEdge(run, clockwise);
                    run.Clear();
                }
            }
            if (run.Count > 0) CreateEdge(run, clockwise);
        }

        int FirstNonUpEdge(bool clockwise, float minNormalY)
        {
            for (int i = 0; i < points.Length; i++)
                if (EdgeNormal(points[i], points[(i + 1) % points.Length], clockwise).y < minNormalY) return i + 1;
            return 0;
        }

        static Vector2 EdgeNormal(Vector2 a, Vector2 b, bool clockwise)
        {
            Vector2 d = (b - a).normalized;
            // Outward normal depends on winding.
            return clockwise ? new Vector2(-d.y, d.x) : new Vector2(d.y, -d.x);
        }

        void CreateEdge(List<Vector3> run, bool clockwise)
        {
            var go = new GameObject("GrassEdge" + edges.Count);
            go.hideFlags = HideFlags.DontSave;
            go.transform.SetParent(transform, false);
            var lr = go.AddComponent<LineRenderer>();
            lr.useWorldSpace = false;
            lr.alignment = LineAlignment.TransformZ;
            lr.textureMode = LineTextureMode.Tile;
            lr.sharedMaterial = edgeMaterial;
            lr.widthMultiplier = edgeWidth;
            lr.numCornerVertices = 2;
            lr.numCapVertices = 0;
            lr.sortingOrder = sortingOrder + 1;

            // Lift the strip so its visual grass line sits on the collider surface.
            var pts = new Vector3[run.Count];
            for (int i = 0; i < run.Count; i++) pts[i] = run[i] + Vector3.up * edgeLift;
            // LineRenderer draws left-to-right textures; reverse runs that go right-to-left.
            if (pts.Length > 1 && pts[pts.Length - 1].x < pts[0].x) System.Array.Reverse(pts);
            lr.positionCount = pts.Length;
            lr.SetPositions(pts);
            edges.Add(go);
        }

        static float SignedArea(Vector2[] p)
        {
            float a = 0f;
            for (int i = 0; i < p.Length; i++)
            {
                Vector2 c = p[i], d = p[(i + 1) % p.Length];
                a += c.x * d.y - d.x * c.y;
            }
            return a * 0.5f;
        }

        /// <summary>Ear-clipping triangulation for simple polygons (either winding).</summary>
        public static int[] Triangulate(Vector2[] p)
        {
            int n = p.Length;
            var tris = new List<int>((n - 2) * 3);
            var idx = new List<int>(n);
            bool ccw = SignedArea(p) > 0f;
            for (int i = 0; i < n; i++) idx.Add(ccw ? i : n - 1 - i);

            int guard = 0;
            while (idx.Count > 3 && guard++ < 10000)
            {
                bool clipped = false;
                for (int i = 0; i < idx.Count; i++)
                {
                    int i0 = idx[(i + idx.Count - 1) % idx.Count], i1 = idx[i], i2 = idx[(i + 1) % idx.Count];
                    Vector2 a = p[i0], b = p[i1], c = p[i2];
                    if (Cross(b - a, c - b) <= 1e-6f) continue; // reflex
                    bool contains = false;
                    for (int j = 0; j < idx.Count; j++)
                    {
                        int k = idx[j];
                        if (k == i0 || k == i1 || k == i2) continue;
                        if (PointInTriangle(p[k], a, b, c)) { contains = true; break; }
                    }
                    if (contains) continue;
                    // Unity uses clockwise front faces: emit a, c, b for a CCW ear.
                    tris.Add(i0); tris.Add(i2); tris.Add(i1);
                    idx.RemoveAt(i);
                    clipped = true;
                    break;
                }
                if (!clipped) break; // degenerate polygon
            }
            if (idx.Count == 3) { tris.Add(idx[0]); tris.Add(idx[2]); tris.Add(idx[1]); }
            return tris.ToArray();
        }

        static float Cross(Vector2 a, Vector2 b) => a.x * b.y - a.y * b.x;

        static bool PointInTriangle(Vector2 p, Vector2 a, Vector2 b, Vector2 c)
        {
            float d1 = Cross(b - a, p - a), d2 = Cross(c - b, p - b), d3 = Cross(a - c, p - c);
            bool neg = d1 < 0 || d2 < 0 || d3 < 0;
            bool pos = d1 > 0 || d2 > 0 || d3 > 0;
            return !(neg && pos);
        }

        void OnDrawGizmosSelected()
        {
            if (points == null) return;
            Gizmos.color = new Color(0.76f, 0.55f, 0.22f);
            for (int i = 0; i < points.Length; i++)
                Gizmos.DrawLine(transform.TransformPoint(points[i]), transform.TransformPoint(points[(i + 1) % points.Length]));
        }
    }
}
