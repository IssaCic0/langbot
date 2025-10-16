from __future__ import annotations

import os
import shutil


required_files = {
    'plugins/__init__.py': 'templates/__init__.py',
    'data/config.yaml': 'templates/config.yaml',
}

required_paths = [
    'temp',
    'data',
    'data/metadata',
    'data/logs',
    'data/labels',
    'plugins',
]


async def generate_files() -> list[str]:
    global required_files, required_paths

    for path in required_paths:
        try:
            os.makedirs(path, exist_ok=True)
        except PermissionError:
            # Surface clearer error context but do not swallow it
            raise

    generated_files = []
    for file, src in required_files.items():
        if not os.path.exists(file):
            parent = os.path.dirname(file)
            if parent and not os.path.exists(parent):
                os.makedirs(parent, exist_ok=True)
            shutil.copyfile(src, file)
            generated_files.append(file)

    return generated_files
