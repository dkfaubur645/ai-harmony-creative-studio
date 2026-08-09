from io import BytesIO
from pathlib import Path
import subprocess
import tempfile
from xml.etree import ElementTree
from zipfile import BadZipFile, ZipFile

from openpyxl import load_workbook
from pypdf import PdfReader
import xlrd


MAX_FILE_BYTES = 20 * 1024 * 1024
MAX_OCR_PAGES = 10
MAX_OCR_IMAGE_BYTES = 30 * 1024 * 1024
MAX_EXCEL_SHEETS = 5
MAX_EXCEL_ROWS = 200
MAX_EXCEL_COLUMNS = 30
MAX_EXCEL_CHARTS = 20

CHART_TYPE_NAMES = {
    "areaChart": "面积图",
    "barChart": "柱状图",
    "bubbleChart": "气泡图",
    "doughnutChart": "圆环图",
    "lineChart": "折线图",
    "pieChart": "饼图",
    "radarChart": "雷达图",
    "scatterChart": "散点图",
    "surfaceChart": "曲面图",
}


class ScannedPdfError(ValueError):
    pass


def extract_document(file_name: str, data: bytes) -> str:
    if len(data) > MAX_FILE_BYTES:
        raise ValueError("文件不能超过20MB")
    suffix = Path(file_name).suffix.lower()
    if suffix == ".xlsx":
        return _extract_xlsx(data)
    if suffix == ".xls":
        return _extract_xls(data)
    if suffix == ".pdf":
        return _extract_pdf(data)
    raise ValueError("仅支持.xls、.xlsx和.pdf文件")


def _extract_xlsx(data: bytes) -> str:
    value_workbook = load_workbook(BytesIO(data), read_only=True, data_only=True)
    formula_workbook = load_workbook(BytesIO(data), read_only=True, data_only=False)
    sections: list[str] = []
    try:
        for sheet_index, value_sheet in enumerate(value_workbook.worksheets[:MAX_EXCEL_SHEETS]):
            formula_sheet = formula_workbook.worksheets[sheet_index]
            rows: list[str] = []
            value_rows = value_sheet.iter_rows(
                max_row=MAX_EXCEL_ROWS,
                max_col=MAX_EXCEL_COLUMNS,
                values_only=False,
            )
            formula_rows = formula_sheet.iter_rows(
                max_row=MAX_EXCEL_ROWS,
                max_col=MAX_EXCEL_COLUMNS,
                values_only=False,
            )
            for value_row, formula_row in zip(value_rows, formula_rows):
                values: list[str] = []
                for value_cell, formula_cell in zip(value_row, formula_row):
                    value_text = "" if value_cell.value is None else str(value_cell.value)
                    if formula_cell.data_type == "f":
                        formula_text = str(formula_cell.value)
                        value_text = (
                            f"{value_text} [公式：{formula_text}]"
                            if value_text
                            else f"[公式：{formula_text}]"
                        )
                    values.append(value_text)
                if any(values):
                    rows.append("\t".join(values))
            sections.append(f"工作表：{value_sheet.title}\n" + "\n".join(rows))
    finally:
        value_workbook.close()
        formula_workbook.close()
    chart_summary = _extract_xlsx_chart_summary(data)
    if chart_summary:
        sections.append("图表摘要\n" + "\n".join(chart_summary))
    content = "\n\n".join(sections).strip()
    if not content:
        raise ValueError("Excel文件没有可读取的数据")
    return content[:100_000]


def _extract_xlsx_chart_summary(data: bytes) -> list[str]:
    summaries: list[str] = []
    try:
        with ZipFile(BytesIO(data)) as archive:
            chart_files = sorted(
                name
                for name in archive.namelist()
                if name.startswith("xl/charts/chart") and name.endswith(".xml")
            )[:MAX_EXCEL_CHARTS]
            for index, chart_file in enumerate(chart_files, start=1):
                root = ElementTree.fromstring(archive.read(chart_file))
                chart_type = "图表"
                for element in root.iter():
                    local_name = element.tag.rsplit("}", 1)[-1]
                    if local_name in CHART_TYPE_NAMES:
                        chart_type = CHART_TYPE_NAMES[local_name]
                        break
                title = _extract_chart_title(root)
                title_suffix = f"；标题：{title}" if title else ""
                summaries.append(f"图表{index}：{chart_type}{title_suffix}")
    except (BadZipFile, ElementTree.ParseError, KeyError):
        return []
    return summaries


def _extract_chart_title(root: ElementTree.Element) -> str:
    for element in root.iter():
        if element.tag.rsplit("}", 1)[-1] != "title":
            continue
        texts = [
            child.text.strip()
            for child in element.iter()
            if child.tag.rsplit("}", 1)[-1] == "t" and child.text and child.text.strip()
        ]
        if texts:
            return " ".join(texts)[:200]
    return ""


def _extract_xls(data: bytes) -> str:
    workbook = xlrd.open_workbook(file_contents=data, on_demand=True)
    sections: list[str] = []
    try:
        for sheet_name in workbook.sheet_names()[:MAX_EXCEL_SHEETS]:
            sheet = workbook.sheet_by_name(sheet_name)
            rows: list[str] = []
            row_count = min(sheet.nrows, MAX_EXCEL_ROWS)
            column_count = min(sheet.ncols, MAX_EXCEL_COLUMNS)
            for row_index in range(row_count):
                values = [
                    str(sheet.cell_value(row_index, column_index)).strip()
                    for column_index in range(column_count)
                ]
                if any(values):
                    rows.append("\t".join(values))
            sections.append(f"工作表：{sheet_name}\n" + "\n".join(rows))
    finally:
        workbook.release_resources()
    content = "\n\n".join(sections).strip()
    if not content:
        raise ValueError("Excel文件没有可读取的数据")
    return content[:100_000]


def _extract_pdf(data: bytes) -> str:
    reader = PdfReader(BytesIO(data))
    pages: list[str] = []
    for index, page in enumerate(reader.pages[:50], start=1):
        text = (page.extract_text() or "").strip()
        if text:
            pages.append(f"第{index}页\n{text}")
    content = "\n\n".join(pages).strip()
    if not content:
        raise ScannedPdfError("PDF没有可提取的文字")
    return content[:100_000]


def render_pdf_pages(data: bytes, pdftoppm_path: str) -> list[bytes]:
    with tempfile.TemporaryDirectory(prefix="ai-studio-ocr-") as temp_dir:
        temp_path = Path(temp_dir)
        input_path = temp_path / "input.pdf"
        output_prefix = temp_path / "page"
        input_path.write_bytes(data)
        try:
            subprocess.run(
                [
                    pdftoppm_path,
                    "-png",
                    "-r",
                    "120",
                    "-f",
                    "1",
                    "-l",
                    str(MAX_OCR_PAGES),
                    str(input_path),
                    str(output_prefix),
                ],
                check=True,
                capture_output=True,
                timeout=120,
            )
        except (FileNotFoundError, subprocess.SubprocessError) as error:
            raise ValueError("扫描PDF需要可用的Poppler pdftoppm组件") from error
        images = [path.read_bytes() for path in sorted(temp_path.glob("page-*.png"))]
        if not images:
            raise ValueError("扫描PDF页面渲染失败")
        if sum(len(image) for image in images) > MAX_OCR_IMAGE_BYTES:
            raise ValueError("扫描PDF页面过大，请拆分后再上传")
        return images
