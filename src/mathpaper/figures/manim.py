"""ManimCE figure renderer."""
import shutil
import tempfile
from pathlib import Path
from typing import Type


class ManimFigure:
    """Renders a ManimCE Scene to a static PNG (last frame).

    White background and whitespace cropping are applied automatically.

    Subclasses define the scene as an inner class inside __init__ so it
    can close over constructor parameters, then call super().__init__().

    Example::

        class MyFigure(ManimFigure):
            def __init__(self, param):
                class _Scene(Scene):
                    def construct(self):
                        ...  # param accessible via closure
                super().__init__(_Scene, "my_figure.png")

    Call render_to(path) to produce the PNG file.
    """

    def __init__(self, scene_class: Type, filename: str):
        self._scene_class = scene_class
        self._filename = filename

    def render_to(self, dest: Path | str) -> Path:
        """Render the scene and save the PNG to dest. Returns dest."""
        dest = Path(dest)
        try:
            from manim import tempconfig
        except ImportError as exc:
            raise ImportError(
                "ManimFigure requires ManimCE: pip install manim"
            ) from exc

        tmpdir = Path(tempfile.mkdtemp())
        stem = Path(self._filename).stem

        try:
            with tempconfig({
                "media_dir": str(tmpdir),
                "save_last_frame": True,
                "write_to_movie": False,
                "output_file": stem,
                "background_color": "#ffffff",
                "verbosity": "WARNING",
                "disable_caching": True,
            }):
                scene = self._scene_class()
                scene.render()

            pngs = sorted(tmpdir.rglob("*.png"), key=lambda p: p.stat().st_mtime)
            if not pngs:
                raise RuntimeError(
                    f"ManimFigure: no PNG produced by scene {self._scene_class.__name__!r}. "
                    "Ensure the scene calls self.add() with at least one mobject."
                )

            self._crop_whitespace(pngs[-1])
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(pngs[-1], dest)
        finally:
            shutil.rmtree(tmpdir, ignore_errors=True)

        return dest

    @staticmethod
    def _crop_whitespace(path: Path, padding: int = 24) -> None:
        """Trim near-white borders from a PNG in-place, leaving a small padding."""
        import numpy as np
        from PIL import Image

        img = Image.open(path).convert("RGB")
        arr = np.array(img)

        is_bg = (arr[:, :, 0] >= 250) & (arr[:, :, 1] >= 250) & (arr[:, :, 2] >= 250)
        content = ~is_bg

        rows = np.any(content, axis=1)
        cols = np.any(content, axis=0)
        if not rows.any():
            return

        h, w = arr.shape[:2]
        r0, r1 = np.where(rows)[0][[0, -1]]
        c0, c1 = np.where(cols)[0][[0, -1]]

        r0 = max(0, r0 - padding)
        r1 = min(h - 1, r1 + padding)
        c0 = max(0, c0 - padding)
        c1 = min(w - 1, c1 + padding)

        img.crop((c0, r0, c1 + 1, r1 + 1)).save(path, format="PNG")
