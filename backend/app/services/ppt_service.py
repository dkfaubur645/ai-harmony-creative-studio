from pathlib import Path
from uuid import uuid4

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import PP_ALIGN
from pptx.util import Inches, Pt

from ..schemas import CreativeResult


BG = RGBColor(5, 12, 27)
PANEL = RGBColor(15, 28, 52)
CYAN = RGBColor(67, 225, 255)
PURPLE = RGBColor(126, 92, 255)
WHITE = RGBColor(247, 250, 255)
MUTED = RGBColor(174, 190, 219)


def _text(
    slide,
    text: str,
    left: float,
    top: float,
    width: float,
    height: float,
    size: int,
    color: RGBColor,
    bold: bool = False,
    align: PP_ALIGN = PP_ALIGN.LEFT,
):
    box = slide.shapes.add_textbox(
        Inches(left), Inches(top), Inches(width), Inches(height)
    )
    frame = box.text_frame
    frame.clear()
    frame.word_wrap = True
    paragraph = frame.paragraphs[0]
    paragraph.text = text
    paragraph.alignment = align
    paragraph.font.name = "HarmonyOS Sans SC"
    paragraph.font.size = Pt(size)
    paragraph.font.bold = bold
    paragraph.font.color.rgb = color
    return box


def _shape(slide, left: float, top: float, width: float, height: float, color: RGBColor,
           radius: bool = True):
    shape_type = MSO_SHAPE.ROUNDED_RECTANGLE if radius else MSO_SHAPE.RECTANGLE
    shape = slide.shapes.add_shape(
        shape_type, Inches(left), Inches(top), Inches(width), Inches(height)
    )
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    return shape


def _background(slide):
    background = slide.background.fill
    background.solid()
    background.fore_color.rgb = BG
    _shape(slide, 0.0, 0.0, 13.333, 0.08, CYAN, False)
    _shape(slide, 12.98, 0.08, 0.35, 7.42, PURPLE, False)


def _local_image_path(image_url: str, output_dir: Path) -> Path | None:
    if not image_url:
        return None
    candidate = output_dir / Path(image_url).name
    if candidate.suffix.lower() not in {".png", ".jpg", ".jpeg"}:
        return None
    return candidate if candidate.exists() else None


def _image_background(slide, image_path: Path):
    slide.shapes.add_picture(
        str(image_path),
        Inches(0),
        Inches(0),
        width=Inches(13.333),
        height=Inches(7.5),
    )
    _shape(slide, 0.0, 0.0, 7.45, 7.5, BG, False)
    _shape(slide, 0.0, 0.0, 13.333, 0.08, CYAN, False)
    _shape(slide, 12.98, 0.08, 0.35, 7.42, PURPLE, False)


def _summary_points(summary: str) -> list[str]:
    normalized = summary.replace("；", "。").replace("，", "。")
    points = [item.strip() for item in normalized.split("。") if item.strip()]
    if not points:
        return [summary]
    return points[:3]


def create_pptx(result: CreativeResult, output_dir: Path) -> Path:
    output_dir.mkdir(parents=True, exist_ok=True)
    presentation = Presentation()
    presentation.slide_width = Inches(13.333)
    presentation.slide_height = Inches(7.5)

    total = len(result.slides)
    for position, item in enumerate(result.slides):
        slide = presentation.slides.add_slide(presentation.slide_layouts[6])
        image_path = _local_image_path(item.imageUrl or result.posterUrl, output_dir)
        if image_path:
            _image_background(slide, image_path)
        else:
            _background(slide)

        if position == 0:
            _shape(slide, 0.72, 0.78, 1.25, 0.42, PURPLE)
            _text(slide, "AI CREATIVE STUDIO", 0.82, 0.85, 1.05, 0.2, 9, WHITE, True)
            title_width = 5.95 if image_path else 8.8
            _text(slide, result.title, 0.72, 1.4, title_width, 1.7, 46, WHITE, True)
            _text(slide, result.slogan, 0.76, 3.05, 5.95 if image_path else 7.8, 0.75, 20, CYAN, True)
            _shape(slide, 0.76, 4.18, 5.95 if image_path else 7.55, 1.35, PANEL)
            _text(slide, item.summary, 1.08, 4.5, 5.28 if image_path else 6.9, 0.72, 17, MUTED)
            if image_path:
                _shape(slide, 10.42, 6.42, 1.82, 0.42, PANEL)
                _text(slide, "AI GENERATED", 10.56, 6.53, 1.52, 0.18, 9, CYAN, True,
                      PP_ALIGN.CENTER)
            else:
                _shape(slide, 9.45, 1.2, 2.55, 2.55, PURPLE)
                _text(slide, "AI", 9.45, 1.75, 2.55, 0.9, 38, WHITE, True, PP_ALIGN.CENTER)
                _text(slide, "HarmonyOS NEXT", 9.45, 4.15, 2.55, 0.35, 13, CYAN, True,
                      PP_ALIGN.CENTER)
        else:
            _text(slide, f"{item.index:02d}", 0.72, 0.62, 0.9, 0.42, 16, CYAN, True)
            _text(slide, item.title, 0.72, 1.12, 5.95 if image_path else 10.8, 0.9, 35, WHITE, True)
            _shape(slide, 0.72, 2.18, 5.95 if image_path else 11.55, 0.04, CYAN, False)
            points = _summary_points(item.summary)
            for point_index, point in enumerate(points):
                top = 2.68 + point_index * 1.08
                _shape(slide, 0.78, top, 0.42, 0.42,
                       CYAN if point_index == 0 else PURPLE)
                _text(slide, str(point_index + 1), 0.78, top + 0.07, 0.42, 0.2,
                      10, BG, True, PP_ALIGN.CENTER)
                _shape(slide, 1.42, top - 0.12, 5.18 if image_path else 10.62, 0.72, PANEL)
                _text(slide, point, 1.75, top + 0.05, 4.52 if image_path else 9.92, 0.35, 16, WHITE,
                      point_index == 0)

            _shape(slide, 0.76, 6.25, 5.9 if image_path else 11.48, 0.52, PANEL)
            _text(slide, result.slogan, 1.0, 6.39, 5.2 if image_path else 9.8, 0.22, 11, MUTED)
            if image_path:
                _shape(slide, 10.42, 6.42, 1.82, 0.42, PANEL)
                _text(slide, "AI GENERATED", 10.56, 6.53, 1.52, 0.18, 9, CYAN, True,
                      PP_ALIGN.CENTER)

        progress_width = 11.5 * ((position + 1) / max(total, 1))
        _shape(slide, 0.72, 7.16, 11.5, 0.05, RGBColor(31, 48, 77), False)
        _shape(slide, 0.72, 7.16, progress_width, 0.05, CYAN, False)
        _text(slide, f"{position + 1:02d} / {total:02d}", 11.2, 6.92, 1.0, 0.2,
              9, MUTED, False, PP_ALIGN.RIGHT)

    output_path = output_dir / f"ai-ppt-{uuid4().hex[:10]}.pptx"
    presentation.save(output_path)
    return output_path
