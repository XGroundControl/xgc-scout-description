# SPDX-License-Identifier: LicenseRef-XGC-NonCommercial-1.0
"""Enforce the visual-only package and its release inventory."""
import hashlib
from pathlib import Path
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = 'scout_description'


class ReleaseTest(unittest.TestCase):
    def test_only_reviewed_assets(self):
        names = {}
        for line in (ROOT / 'ASSET_SHA256SUMS').read_text().splitlines():
            digest, path = line.split('  ')
            self.assertNotIn(path, names)
            names[path] = digest
        paths = {
            p.relative_to(ROOT).as_posix()
            for folder in ('meshes', 'urdf')
            for p in (ROOT / folder).rglob('*') if p.is_file()
        }
        if (ROOT / 'modeling/visual_variants.json').exists():
            paths.add('modeling/visual_variants.json')
        self.assertEqual(paths, set(names))
        for path in sorted(paths):
            full = ROOT / path
            self.assertFalse(full.is_symlink())
            self.assertEqual(full.resolve(), full)
            self.assertEqual(hashlib.sha256(full.read_bytes()).hexdigest(), names[path], path)

    def test_mesh_resolution_and_role(self):
        for name in ('launch', 'rviz', 'config', 'src'):
            self.assertFalse((ROOT / name).exists(), name)
        for path in (ROOT / 'urdf').glob('*.urdf'):
            root = ET.parse(path).getroot()
            self.assertEqual(root.tag, 'robot')
            for name in ('collision', 'inertial', 'transmission', 'gazebo', 'plugin', 'ros2_control'):
                self.assertFalse(root.findall('.//' + name), name)
            for mesh in root.findall('.//mesh'):
                prefix = 'package://' + PACKAGE + '/'
                uri = mesh.attrib['filename']
                self.assertTrue(uri.startswith(prefix), uri)
                asset = (ROOT / uri[len(prefix):]).resolve()
                self.assertIn(ROOT, asset.parents)
                self.assertTrue(asset.is_file(), uri)


if __name__ == '__main__':
    unittest.main()
