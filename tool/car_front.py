"""Memisahkan panel kap dari muka mobil dan mengisi ruang di bawahnya.

Di model aslinya seluruh muka mobil (kap, spatbor, bumper, lampu) adalah satu
potongan, dan di bawahnya hanya ada kotak kasar. Di sini hanya panel di antara
kedua lampu yang menjadi kap, dan ruang di bawahnya menjadi bagasi depan.

Sumbu model: X ke kiri mobil, Y ke belakang, Z ke atas, dalam meter.
"""

import numpy as np

HOOD_ORIGIN = np.array([0, -2.3793885707855225, 0.17601461708545685])
GAP = 0.004  # Celah di sekeliling kap yang tertutup.
TRUNK_REAR = -1.84  # Di depan dasbor.
TRUNK_FLOOR = 0.48

MATERIALS = {
    "Seal": dict(baseColorFactor=[0.006, 0.006, 0.006, 1], roughnessFactor=0.7),
    "Trunk": dict(baseColorFactor=[0.05, 0.055, 0.06, 1], roughnessFactor=0.9),
    "Case": dict(baseColorFactor=[0.16, 0.17, 0.18, 1], roughnessFactor=0.55),
    "Cable": dict(baseColorFactor=[0.5, 0.52, 0.52, 1], roughnessFactor=0.5),
    "TrunkLight": dict(baseColorFactor=[1, 1, 1, 1], roughnessFactor=1),
}


class Buffers:
    """Membaca dan menambah data titik pada sebuah glTF."""

    TYPES = {5126: "<f4", 5125: "<u4", 5123: "<u2"}
    SIZES = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}

    def __init__(self, gltf, binary):
        self.gltf = gltf
        self.binary = bytearray(binary)

    def read(self, index):
        accessor = self.gltf["accessors"][index]
        view = self.gltf["bufferViews"][accessor["bufferView"]]
        size = self.SIZES[accessor["type"]]
        start = view.get("byteOffset", 0) + accessor.get("byteOffset", 0)
        kind = np.dtype(self.TYPES[accessor["componentType"]])
        assert view.get("byteStride", kind.itemsize * size) == kind.itemsize * size
        flat = np.frombuffer(self.binary, kind, accessor["count"] * size, start)
        return flat.reshape(-1, size).copy()

    def add(self, values, component, kind):
        values = np.asarray(values, self.TYPES[component])
        while len(self.binary) % 4:
            self.binary.append(0)
        self.gltf["bufferViews"].append(
            dict(buffer=0, byteOffset=len(self.binary), byteLength=values.nbytes)
        )
        self.binary.extend(values.tobytes())
        accessor = dict(
            bufferView=len(self.gltf["bufferViews"]) - 1,
            componentType=component,
            count=len(values),
            type=kind,
        )
        if kind == "VEC3":
            accessor.update(
                min=values.min(0).tolist(), max=values.max(0).tolist()
            )
        self.gltf["accessors"].append(accessor)
        return len(self.gltf["accessors"]) - 1

    def primitive(self, attributes, triangles, material):
        kinds = {2: "VEC2", 3: "VEC3", 4: "VEC4"}
        return dict(
            attributes={
                name: self.add(v, 5126, kinds[v.shape[1]])
                for name, v in attributes.items()
            },
            indices=self.add(np.reshape(triangles, (-1, 1)), 5125, "SCALAR"),
            material=material,
        )


def hood_outline(inset):
    """Bentuk kap dari atas: menyempit ke depan dengan sudut depan membulat.
    Cembung dan berlawanan arah jarum jam, dan melewati tepi belakang kap."""
    angles = np.linspace(np.pi, 2 * np.pi, 41)
    curve = lambda v: np.sign(v) * np.abs(v) ** 0.55
    x = 0.485 * curve(np.cos(angles))
    y = -1.98 + 0.26 * curve(np.sin(angles))
    x, y = x * (1 + 0.32 * (y + 1.98)), y
    widest = 0.485 * (1 + 0.32 * 0.78)
    points = np.vstack(
        [np.column_stack([x, y]), [widest, -1.2], [-widest, -1.2]]
    )
    ahead = np.roll(points, -1, 0) - points
    normal = np.column_stack([-ahead[:, 1], ahead[:, 0]])
    normal /= np.linalg.norm(normal, axis=1, keepdims=True)
    # Geser tiap sisi ke dalam, lalu ambil lagi titik potongnya.
    base = points + normal * inset
    result = []
    for i in range(len(points)):
        a, u, b, v = base[i - 1], ahead[i - 1], base[i], ahead[i]
        cross = u[0] * v[1] - u[1] * v[0]
        if abs(cross) < 1e-9:
            result.append(b)
            continue
        t = ((b[0] - a[0]) * v[1] - (b[1] - a[1]) * v[0]) / cross
        result.append(a + u * t)
    return np.array(result)


def cut(vertices, triangles, outline):
    """Memotong segitiga di garis [outline]. Kolom 0 dan 1 adalah X dan Y.
    Mengembalikan daftar poligon di dalam dan di luar garisnya."""
    inside, outside = [], []
    edges = list(zip(outline, np.roll(outline, -1, 0)))
    low, high = outline.min(0), outline.max(0)
    for triangle in triangles:
        piece = [vertices[i] for i in triangle]
        flat = np.array([p[:2] for p in piece])
        if (flat.max(0) < low).any() or (flat.min(0) > high).any():
            outside.append(piece)
            continue
        for a, b in edges:
            side = [
                (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
                for p in piece
            ]
            if min(side) >= 0:
                continue
            keep, drop = [], []
            for i, p in enumerate(piece):
                q, s, r = piece[i - 1], side[i], side[i - 1]
                if s * r < 0:
                    middle = q + (p - q) * (r / (r - s))
                    keep.append(middle)
                    drop.append(middle)
                (keep if s >= 0 else drop).append(p)
            if len(drop) > 2:
                outside.append(drop)
            piece = keep
            if len(piece) < 3:
                break
        if len(piece) > 2:
            inside.append(piece)
    return inside, outside


def height_at(surfaces, x, y):
    """Tinggi permukaan di (x, y), atau NaN kalau tidak ada."""
    best = np.nan
    for vertices, triangles in surfaces:
        a, b, c = (vertices[triangles[:, i]] for i in range(3))
        u, v = b - a, c - a
        area = u[:, 0] * v[:, 1] - v[:, 0] * u[:, 1]
        area = np.where(np.abs(area) < 1e-12, np.nan, area)
        dx, dy = x - a[:, 0], y - a[:, 1]
        s = (dx * v[:, 1] - v[:, 0] * dy) / area
        t = (u[:, 0] * dy - dx * u[:, 1]) / area
        hit = (s >= 0) & (t >= 0) & (s + t <= 1)
        if hit.any():
            best = np.nanmax(
                [best, (a[:, 2] + s * u[:, 2] + t * v[:, 2])[hit].max()]
            )
    return best


def rim(outline, surfaces):
    """Tepi kap sebagai garis tertutup di permukaan bodi. Sisi belakangnya
    mengikuti pangkal kaca depan."""

    def rear(x):
        for y in np.arange(-1.25, -1.9, -0.003):
            if not np.isnan(height_at(surfaces, x, y)):
                return y - 0.003
        raise ValueError(f"tidak ada kap di x={x}")

    front = outline[:41]
    corner_y = next(
        y
        for y in np.arange(-1.25, -1.9, -0.003)
        if not np.isnan(
            height_at(
                surfaces,
                np.interp(y, [front[-1, 1], -1.2], [front[-1, 0], outline[41, 0]])
                - 0.002,
                y,
            )
        )
    )
    corner_x = np.interp(
        corner_y, [front[-1, 1], -1.2], [front[-1, 0], outline[41, 0]]
    )
    right = np.linspace(front[-1], [corner_x, corner_y], 24)[1:]
    xs = np.linspace(corner_x, -corner_x, 50)[1:-1]
    back = np.array([[x, rear(x)] for x in xs])
    left = right[::-1] * [-1, 1]
    loop = np.vstack([front, right, back, left])
    z = np.array([height_at(surfaces, x, y) for x, y in loop])
    known = ~np.isnan(z)
    steps = np.arange(len(z))
    z = np.interp(steps, steps[known], z[known], period=len(z))
    return np.column_stack([loop, z])


def strip(upper, lower, closed=True):
    """Pita di antara dua garis. Sisi depannya menghadap ke dalam atau ke
    atas untuk garis yang berlawanan arah jarum jam."""
    n = len(upper)
    vertices = np.vstack([upper, lower])
    triangles = []
    for i in range(n if closed else n - 1):
        j = (i + 1) % n
        triangles += [[i, j, n + j], [i, n + j, n + i]]
    return vertices, np.array(triangles)


def fan(loop):
    n = len(loop)
    vertices = np.vstack([loop, loop.mean(0)])
    return vertices, np.array([[i, (i + 1) % n, n] for i in range(n)])


def flipped(shape):
    return shape[0], shape[1][:, ::-1]


def merged(*shapes):
    vertices, triangles, offset = [], [], 0
    for v, t in shapes:
        vertices.append(v)
        triangles.append(t + offset)
        offset += len(v)
    return np.vstack(vertices), np.vstack(triangles)


def rounded_box(center, size, radius):
    """Kotak bersudut bulat dengan tepi atas dimiringkan."""
    angles = np.linspace(0, 2 * np.pi, 33)[:-1]

    def ring(shrink, z):
        half = np.array(size[:2]) / 2 - radius
        corner = np.sign(np.column_stack([np.cos(angles), np.sin(angles)]))
        turn = np.column_stack([np.cos(angles), np.sin(angles)])
        flat = corner * half + turn * (radius - shrink)
        return np.column_stack([flat + center[:2], np.full(len(flat), z)])

    bottom, top = center[2], center[2] + size[2]
    seam = bottom + size[2] * 0.62
    rings = [
        ring(0, bottom),
        ring(0, seam - 0.004),
        ring(0.004, seam - 0.004),
        ring(0.004, seam + 0.004),
        ring(0, seam + 0.004),
        ring(0, top - 0.012),
        ring(0.012, top),
    ]
    sides = [flipped(strip(b, a)) for a, b in zip(rings, rings[1:])]
    sides = [flipped(side) for side in sides]
    return merged(*[flipped(s) for s in sides], fan(rings[-1]))


def tube(path, radius):
    path = np.asarray(path, float)
    ahead = np.gradient(path, axis=0)
    ahead /= np.linalg.norm(ahead, axis=1, keepdims=True)
    side = np.cross(ahead, [0, 0, 1])
    side /= np.linalg.norm(side, axis=1, keepdims=True)
    up = np.cross(side, ahead)
    turns = np.linspace(0, 2 * np.pi, 11)[:-1]
    rings = [
        path + radius * (np.cos(t) * side + np.sin(t) * up) for t in turns
    ]
    return merged(
        *[
            strip(rings[i], rings[(i + 1) % len(rings)], closed=False)
            for i in range(len(rings))
        ]
    )


def smooth_normals(vertices, triangles):
    a, b, c = (vertices[triangles[:, i]] for i in range(3))
    faces = np.cross(b - a, c - a)
    normals = np.zeros_like(vertices)
    for i in range(3):
        np.add.at(normals, triangles[:, i], faces)
    length = np.linalg.norm(normals, axis=1, keepdims=True)
    return np.where(length > 1e-12, normals / np.maximum(length, 1e-12), [0, 0, 1])


def build_trunk(opening):
    """Bagasi depan di bawah [opening], beserta isinya."""
    ahead = np.roll(opening, -1, 0) - np.roll(opening, 1, 0)
    inward = np.column_stack([-ahead[:, 1], ahead[:, 0]])
    inward /= np.linalg.norm(inward, axis=1, keepdims=True)

    lip = opening - [0, 0, 0.01]
    ledge = opening.copy()
    ledge[:, :2] += inward * 0.012
    ledge[:, 2] -= 0.018

    front = opening[:, 1].min() + 0.04
    widest = np.abs(opening[np.abs(opening[:, 1] - TRUNK_REAR) < 0.03, 0]).max()

    def ring(shrink, z=None, drop=0):
        flat = opening[:, :2] + inward * (0.04 + shrink)
        flat[:, 0] = flat[:, 0].clip(-widest + 0.04 + shrink, widest - 0.04 - shrink)
        flat[:, 1] = flat[:, 1].clip(front + shrink, TRUNK_REAR - shrink)
        top = 0.774 + (flat[:, 1] - TRUNK_REAR) * 0.36 - drop
        return np.column_stack([flat, top if z is None else np.full(len(flat), z)])

    rings = [
        ring(0),
        ring(0.004, drop=0.02),
        ring(0.012, TRUNK_FLOOR + 0.04),
        ring(0.022, TRUNK_FLOOR + 0.012),
        ring(0.045, TRUNK_FLOOR),
    ]
    walls = [strip(a, b) for a, b in zip(rings, rings[1:])]

    turns = np.linspace(0, 2 * np.pi * 4, 150)
    radius = 0.118 - 0.012 * np.sin(turns / 8) ** 2
    coil = np.column_stack(
        [
            0.21 + radius * np.cos(turns),
            -2.025 + radius * np.sin(turns),
            TRUNK_FLOOR + 0.014 + turns / (2 * np.pi) * 0.02,
        ]
    )
    plug = np.linspace([0.13, -2.02, TRUNK_FLOOR + 0.07], [0.27, -2.03, TRUNK_FLOOR + 0.075], 6)
    lamp = np.array(
        [[x, TRUNK_REAR - 0.012, z] for x, z in
         [(0.3, 0.7), (-0.3, 0.7), (-0.3, 0.688), (0.3, 0.688)]]
    )
    return {
        "Paint": strip(opening, lip),
        "Seal": merged(strip(lip, ledge), strip(ledge, rings[0])),
        "Trunk": merged(*walls, fan(rings[-1])),
        "Case": merged(
            rounded_box((-0.17, -2.025, TRUNK_FLOOR), (0.38, 0.23, 0.13), 0.025),
            tube(plug, 0.02),
        ),
        "Cable": tube(coil, 0.0105),
        "TrunkLight": (lamp, np.array([[0, 1, 2], [0, 2, 3]])),
    }


def split_front(gltf, binary):
    """Mengubah [gltf] di tempat, dan mengembalikan data binernya yang baru."""
    buffers = Buffers(gltf, binary)
    nodes = gltf["nodes"]
    index = {node.get("name"): i for i, node in enumerate(nodes)}
    primitive = lambda name: gltf["meshes"][nodes[index[name]]["mesh"]][
        "primitives"
    ][0]
    paint = primitive("BodyHood")["material"]
    lining = primitive("BodyHoodInterior01")["material"]

    def load(name, origin):
        p = primitive(name)
        # POSITION harus di depan, karena dipakai saat memotong.
        names = ["POSITION"] + [a for a in p["attributes"] if a != "POSITION"]
        arrays = [buffers.read(p["attributes"][a]).astype(float) for a in names]
        arrays[0] = arrays[0] + origin
        widths = [a.shape[1] for a in arrays]
        triangles = buffers.read(p["indices"]).reshape(-1, 3).astype(int)
        return names, widths, np.hstack(arrays), triangles

    def pack(names, widths, polygons, origin, material):
        rows, triangles = [], []
        for polygon in polygons:
            start = len(rows)
            rows.extend(polygon)
            triangles += [
                [start, start + i, start + i + 1]
                for i in range(1, len(polygon) - 1)
            ]
        rows, inverse = np.unique(
            np.round(np.array(rows), 6), axis=0, return_inverse=True
        )
        triangles = inverse.reshape(-1)[np.array(triangles)]
        ends = np.cumsum(widths)
        attributes = {
            name: rows[:, end - width : end]
            for name, width, end in zip(names, widths, ends)
        }
        attributes["POSITION"] = attributes["POSITION"] - origin
        for name in ("NORMAL", "TANGENT"):
            if name in attributes:
                v = attributes[name].copy()
                v[:, :3] /= np.linalg.norm(v[:, :3], axis=1, keepdims=True)
                if name == "TANGENT":
                    v[:, 3] = np.sign(v[:, 3])
                attributes[name] = v
        return buffers.primitive(attributes, triangles, material)

    def shape(vertices, triangles, material, origin=0):
        attributes = {
            "POSITION": vertices - origin,
            "NORMAL": smooth_normals(vertices, triangles),
        }
        return buffers.primitive(attributes, triangles, material)

    def add_node(name, primitives, **extra):
        gltf["meshes"].append({"name": name, "primitives": primitives})
        nodes.append({"name": name, "mesh": len(gltf["meshes"]) - 1, **extra})
        return len(nodes) - 1

    def child_origin(name):
        node = nodes[index[name]]
        return HOOD_ORIGIN + (
            node["matrix"][12:15] if "matrix" in node else node["translation"]
        )

    skin = load("BodyHood", HOOD_ORIGIN)
    under, grill, mesh = (
        load(name, child_origin(name))
        for name in ("BodyHoodInterior01", "BodyHoodTopgrill", "BodyHoodInterior02")
    )
    outer = [(s[2][:, :3], s[3]) for s in (skin, grill)]
    inner = [(s[2][:, :3], s[3]) for s in (under, mesh)]

    opening_outline, panel_outline = hood_outline(0), hood_outline(GAP)
    opening, edge = rim(opening_outline, outer), rim(panel_outline, outer)

    panel, _ = cut(skin[2], skin[3], panel_outline)
    _, nose = cut(skin[2], skin[3], opening_outline)
    panel_lining, _ = cut(under[2], under[3], panel_outline)
    _, nose_lining = cut(under[2], under[3], opening_outline)

    # Tebal kap: lipatan cat, lalu disambung ke lapisan dalamnya.
    fold = edge - [0, 0, 0.018]
    depth = np.array([height_at(inner, x, y) for x, y, _ in edge])
    depth = np.where(np.isnan(depth), edge[:, 2] - 0.035, depth)
    joint = np.column_stack([edge[:, :2], np.minimum(depth, fold[:, 2] - 0.004)])

    hood = nodes[index["BodyHood"]]
    base = dict(translation=HOOD_ORIGIN.tolist())
    back = dict(translation=(-HOOD_ORIGIN).tolist())
    children = hood["children"]
    fixed = [index["BodyHoodUnder"], index["BodyHeadlights"]]

    gltf["meshes"][hood["mesh"]]["primitives"] = [
        pack(*skin[:2], panel, HOOD_ORIGIN, paint),
        shape(*flipped(strip(edge, fold)), paint, HOOD_ORIGIN),
        shape(*flipped(strip(fold, joint)), lining, HOOD_ORIGIN),
        pack(*under[:2], panel_lining, HOOD_ORIGIN, lining),
    ]
    hood["children"] = [
        index["BodyHoodTopgrill"],
        index["BodyHoodInterior02"],
    ]
    assert set(children) == {*hood["children"], *fixed, index["BodyHoodInterior01"]}
    nose_node = add_node(
        "BodyNose",
        [
            pack(*skin[:2], nose, HOOD_ORIGIN, paint),
            pack(*under[:2], nose_lining, HOOD_ORIGIN, lining),
        ],
        children=fixed,
        **base,
    )

    materials = {"Paint": paint}
    for name, look in MATERIALS.items():
        material = dict(
            name=name,
            doubleSided=True,
            pbrMetallicRoughness=dict(metallicFactor=0, **look),
        )
        if name == "TrunkLight":
            material["emissiveFactor"] = [0.9, 0.95, 1]
        materials[name] = len(gltf["materials"])
        gltf["materials"].append(material)
    trunk = add_node(
        "InteriorFrontTrunk",
        [
            shape(*part, materials[name])
            for name, part in build_trunk(opening).items()
        ],
    )
    body = nodes[index["BodyUnderside"]]
    body["children"] = [
        c for c in body["children"] if c != index["Engine"]
    ] + [nose_node, trunk]
    return bytes(buffers.binary)
