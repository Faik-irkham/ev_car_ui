"""Menyiapkan assets/models/car.glb dari model "Car Concept" milik Khronos.

Sumber (CC BY 4.0, Eric Chadwick / Darmstadt Graphics Group GmbH):
https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/CarConcept

Logo Khronos tidak termasuk lisensi itu, jadi semua tekstur dan bagian yang
memuatnya dibuang di sini.

    python3 tool/prepare_car_model.py CarConcept.glb assets/models/car.glb

Butuh Pillow dan numpy.
"""

import io
import json
import struct
import sys

from PIL import Image

from car_front import split_front

LOGO_TEXTURE_IMAGES = {3, 10, 11}  # Logo di emisi/pelat, dan dinding ban.
DROPPED_NODES = {
    "InteriorSteeringEmblem",
    "BodyWindshieldWipers",
    "BodyWindshieldWipersBase",
}
AO_IMAGE = 2
AO_SIZE = 1024
WHITE = [0.56, 0.58, 0.58, 1]


def read_glb(path):
    data = open(path, "rb").read()
    json_length = struct.unpack("<I", data[12:16])[0]
    return json.loads(data[20 : 20 + json_length]), data[28 + json_length :]


def texture_refs(value):
    """Semua dict {"index": n} tekstur di dalam sebuah material."""
    if isinstance(value, dict):
        for key, child in value.items():
            if key.endswith("Texture") and "index" in child:
                yield value, key
            else:
                yield from texture_refs(child)


def restyle(material, gltf):
    name = material.get("name", "")
    pbr = material.setdefault("pbrMetallicRoughness", {})
    for owner, key in list(texture_refs(material)):
        if gltf["textures"][owner[key]["index"]]["source"] in LOGO_TEXTURE_IMAGES:
            del owner[key]
            if key == "emissiveTexture":
                material.pop("emissiveFactor", None)

    if name.startswith("Paint 1"):
        material.pop("normalTexture", None)
        pbr.update(baseColorFactor=WHITE, metallicFactor=0, roughnessFactor=0.35)
        material["extensions"] = {
            "KHR_materials_clearcoat": {
                "clearcoatFactor": 1,
                "clearcoatRoughnessFactor": 0.05,
            }
        }
    elif name.startswith("Paint 2"):
        material.pop("normalTexture", None)
        material.pop("extensions", None)
        pbr.update(
            baseColorFactor=[0.02, 0.025, 0.028, 1],
            metallicFactor=0.3,
            roughnessFactor=0.25,
        )
    elif name.startswith("Interior 3"):
        pbr["baseColorFactor"] = [0.55, 0.56, 0.54, 1]
    elif name == "Glass":
        # Transmisi mahal di ponsel. Kaca gelap transparan sudah cukup.
        material.pop("extensions", None)
        material["alphaMode"] = "BLEND"
        pbr.update(
            baseColorFactor=[0.01, 0.014, 0.016, 0.84],
            metallicFactor=0,
            roughnessFactor=0.05,
        )
    elif name == "Tireside":
        pbr["baseColorFactor"] = [0.012, 0.012, 0.012, 1]
    elif name == "License":
        pbr["baseColorFactor"] = [0.02, 0.02, 0.02, 1]
    elif name == "Brake":
        pbr["baseColorFactor"] = [0.16, 0.7, 0.45, 1]


def main(source, target):
    gltf, binary = read_glb(source)
    gltf.pop("extensions", None)
    for mesh in gltf["meshes"]:
        for primitive in mesh["primitives"]:
            primitive.pop("extensions", None)
    for index, material in enumerate(gltf["materials"]):
        material.setdefault("name", f"Trim{index}")
        restyle(material, gltf)
    binary = split_front(gltf, binary)

    # Hanya simpan yang masih terpakai, dengan indeks baru.
    kept = {k: [] for k in ("nodes", "meshes", "materials", "textures", "images")}
    kept.update(accessors=[], bufferViews=[])
    index_of = {k: {} for k in kept}
    blob = bytearray()

    def add_view(data, view):
        while len(blob) % 4:
            blob.append(0)
        entry = {k: v for k, v in view.items() if k != "extensions"}
        entry.update(buffer=0, byteOffset=len(blob), byteLength=len(data))
        blob.extend(data)
        kept["bufferViews"].append(entry)
        return len(kept["bufferViews"]) - 1

    def view_bytes(index):
        view = gltf["bufferViews"][index]
        start = view.get("byteOffset", 0)
        return binary[start : start + view["byteLength"]], view

    def once(kind, index, build):
        if index not in index_of[kind]:
            item = build(dict(gltf[kind][index]))
            index_of[kind][index] = len(kept[kind])
            kept[kind].append(item)
        return index_of[kind][index]

    def accessor(index):
        def build(item):
            view = item["bufferView"]
            if view not in index_of["bufferViews"]:
                index_of["bufferViews"][view] = add_view(*view_bytes(view))
            item["bufferView"] = index_of["bufferViews"][view]
            return item

        return once("accessors", index, build)

    def image(index):
        def build(item):
            data, view = view_bytes(item["bufferView"])
            if index == AO_IMAGE:
                picture = Image.open(io.BytesIO(data)).convert("RGB")
                out = io.BytesIO()
                picture.resize((AO_SIZE, AO_SIZE), Image.LANCZOS).save(
                    out, "PNG", optimize=True
                )
                data = out.getvalue()
            return {
                "mimeType": item["mimeType"],
                "bufferView": add_view(data, {}),
            }

        return once("images", index, build)

    def texture(index):
        def build(item):
            item["source"] = image(item["source"])
            return item

        return once("textures", index, build)

    def material(index):
        def build(item):
            for owner, key in list(texture_refs(item)):
                owner[key] = {**owner[key], "index": texture(owner[key]["index"])}
            return item

        return once("materials", index, build)

    def mesh(index):
        def build(item):
            item["primitives"] = [
                {
                    **p,
                    "attributes": {
                        k: accessor(v) for k, v in p["attributes"].items()
                    },
                    "indices": accessor(p["indices"]),
                    "material": material(p["material"]),
                }
                for p in item["primitives"]
            ]
            return item

        return once("meshes", index, build)

    def node(index):
        item = dict(gltf["nodes"][index])
        if item.get("name") in DROPPED_NODES:
            return None
        if "mesh" in item:
            item["mesh"] = mesh(item["mesh"])
        children = [node(c) for c in item.pop("children", [])]
        children = [c for c in children if c is not None]
        if children:
            item["children"] = children
        kept["nodes"].append(item)
        return len(kept["nodes"]) - 1

    roots = [node(n) for n in gltf["scenes"][0]["nodes"]]
    output = {
        "asset": {
            "version": "2.0",
            "copyright": "CC BY 4.0, Eric Chadwick / Darmstadt Graphics Group "
            "GmbH, 2024. Modified: logos removed, repainted, simplified, "
            "hood panel separated, front trunk added.",
        },
        "scene": 0,
        "scenes": [{"nodes": [r for r in roots if r is not None]}],
        "samplers": gltf["samplers"],
        "buffers": [{"byteLength": len(blob)}],
        **kept,
    }
    used = json.dumps(output)
    output["extensionsUsed"] = [
        e for e in gltf["extensionsUsed"] if f'"{e}"' in used
    ]

    body = json.dumps(output, separators=(",", ":")).encode()
    body += b" " * (-len(body) % 4)
    blob.extend(b"\0" * (-len(blob) % 4))
    with open(target, "wb") as out:
        out.write(struct.pack("<4sII", b"glTF", 2, 28 + len(body) + len(blob)))
        out.write(struct.pack("<I4s", len(body), b"JSON") + body)
        out.write(struct.pack("<I4s", len(blob), b"BIN\0") + blob)


if __name__ == "__main__":
    main(*sys.argv[1:])
