"""Writes body, painted skin, bones and moves as one GLB."""
import json, math, struct
import numpy as np


def turn(x=0, y=0, z=0):
    """Degrees about x, then y, then z -> quaternion."""
    q = np.array([0, 0, 0, 1.0])
    for a, axis in ((z, 2), (y, 1), (x, 0)):
        r = np.zeros(4); r[axis] = math.sin(math.radians(a) / 2); r[3] = math.cos(math.radians(a) / 2)
        q = np.array([q[3] * r[0] + q[0] * r[3] + q[1] * r[2] - q[2] * r[1], q[3] * r[1] - q[0] * r[2] + q[1] * r[3] + q[2] * r[0], q[3] * r[2] + q[0] * r[1] - q[1] * r[0] + q[2] * r[3], q[3] * r[3] - q[:3] @ r[:3]])
    return q


def save(path, body, picture, moves):
    """moves: name -> (seconds, [pose, ...]), each pose {joint: (x, y, z) degrees or a quaternion, 'hips+': (x, y, z) metres}: bones.bake() makes them."""
    blob, views, access = bytearray(), [], []

    def put(a, kind, target=None, minmax=False):
        a = np.asarray(a); blob.extend(b'\0' * (-len(blob) % 4)); v = {'buffer': 0, 'byteOffset': len(blob), 'byteLength': a.nbytes}
        if target: v['target'] = target
        views.append(v); blob.extend(a.tobytes()); types = {np.dtype('float32'): 5126, np.dtype('uint16'): 5123, np.dtype('uint32'): 5125}
        one = {'bufferView': len(views) - 1, 'componentType': types[a.dtype], 'count': len(a), 'type': kind}
        if minmax: b = a.reshape(len(a), -1); one['min'], one['max'] = b.min(0).tolist(), b.max(0).tolist()
        access.append(one); return len(access) - 1

    F = lambda a: np.array(a, 'float32'); names = body.names
    at = {'POSITION': put(F(body.p), 'VEC3', 34962, True), 'NORMAL': put(F(body.n), 'VEC3', 34962), 'TEXCOORD_0': put(F(body.uv), 'VEC2', 34962), 'JOINTS_0': put(np.array(body.j, 'uint16'), 'VEC4', 34962), 'WEIGHTS_0': put(F(body.w), 'VEC4', 34962)}
    order = put(np.array(body.f, 'uint32').reshape(-1), 'SCALAR', 34963)
    local = {n: body.at[n] - (body.at[body.parent[n]] if body.parent[n] else 0) for n in names}
    nodes = [{'name': n, 'translation': [float(q) for q in local[n]], **({'children': c} if (c := [names.index(k) for k in names if body.parent[k] == n]) else {})} for n in names]
    binds = np.stack([np.eye(4) for _ in names]); binds[:, 3, :3] = [-body.at[n] for n in names]
    bind = put(F(binds.reshape(-1, 16)), 'MAT4'); nodes.append({'name': 'body', 'mesh': 0, 'skin': 0}); tracks = []
    for name, (long, poses) in moves.items():
        t = np.arange(len(poses)) / (len(poses) - 1); time = put(F(t * long), 'SCALAR', None, True); ch, sm = [], []
        for j, joint in enumerate(names):
            keys = np.array([q if len(q := p.get(joint, (0, 0, 0))) == 4 else turn(*q) for p in poses])
            for i in range(1, len(keys)): keys[i] *= 1 if keys[i] @ keys[i - 1] >= 0 else -1
            sm.append({'input': time, 'output': put(F(keys), 'VEC4')}); ch.append({'sampler': len(sm) - 1, 'target': {'node': j, 'path': 'rotation'}})
        sm.append({'input': time, 'output': put(F([local['hips'] + np.array(p.get('hips+', (0, 0, 0))) for p in poses]), 'VEC3')}); ch.append({'sampler': len(sm) - 1, 'target': {'node': names.index('hips'), 'path': 'translation'}})
        tracks.append({'name': name, 'samplers': sm, 'channels': ch})
    blob.extend(b'\0' * (-len(blob) % 4))
    with open(picture, 'rb') as f: png = f.read()
    views.append({'buffer': 0, 'byteOffset': len(blob), 'byteLength': len(png)}); blob.extend(png); blob.extend(b'\0' * (-len(blob) % 4))
    doc = {'asset': {'version': '2.0', 'generator': 'tools/painted'}, 'scene': 0, 'scenes': [{'nodes': [0, len(nodes) - 1]}], 'nodes': nodes, 'skins': [{'joints': list(range(len(names))), 'inverseBindMatrices': bind, 'skeleton': 0}],
           'meshes': [{'name': 'body', 'primitives': [{'attributes': at, 'indices': order, 'material': 0}]}], 'materials': [{'name': 'painted', 'pbrMetallicRoughness': {'baseColorTexture': {'index': 0}, 'metallicFactor': 0, 'roughnessFactor': 1}}],
           'textures': [{'source': 0, 'sampler': 0}], 'samplers': [{'magFilter': 9729, 'minFilter': 9987}], 'images': [{'bufferView': len(views) - 1, 'mimeType': 'image/png'}], 'animations': tracks, 'accessors': access, 'bufferViews': views, 'buffers': [{'byteLength': len(blob)}]}
    text = json.dumps(doc, separators=(',', ':')).encode(); text += b' ' * (-len(text) % 4)
    with open(path, 'wb') as f: f.write(struct.pack('<III', 0x46546C67, 2, 28 + len(text) + len(blob)) + struct.pack('<II', len(text), 0x4E4F534A) + text + struct.pack('<II', len(blob), 0x004E4942) + blob)
