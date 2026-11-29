"""Append actual student screenshots to a visually checked report body PDF."""
from __future__ import annotations

import argparse
import re
from io import BytesIO
from pathlib import Path

from PIL import Image
from pypdf import PdfReader, PdfWriter
from reportlab.lib.pagesizes import A3, landscape
from reportlab.lib.utils import ImageReader
from reportlab.pdfgen.canvas import Canvas


def natural(path: Path):
    return [int(part) if part.isdigit() else part.casefold() for part in re.split(r"(\d+)", path.name)]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--body", required=True, type=Path)
    parser.add_argument("--screenshots", required=True, type=Path)
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()
    if args.body.resolve() == args.out.resolve():
        raise ValueError("Keep the editable body PDF separate from the combined output")
    body = PdfReader(args.body)
    if len(body.pages) > 8:
        raise ValueError("Report body exceeds eight pages")
    files = sorted((p for p in args.screenshots.iterdir() if p.suffix.lower() in {".png", ".jpg", ".jpeg"}), key=natural)
    if not files:
        raise ValueError("No actual screenshots found; no appendix was fabricated")
    writer = PdfWriter()
    for page in body.pages:
        writer.add_page(page)
    for path in files:
        with Image.open(path) as source:
            image = source.convert("RGB")
            iw, ih = image.size
            page_size = landscape(A3) if iw >= ih else A3
            width, height = page_size
            scale = min((width-48)/iw, (height-76)/ih)
            stream = BytesIO()
            canvas = Canvas(stream, pagesize=page_size)
            canvas.setFont("Helvetica", 12)
            canvas.drawString(24, height-28, "Appendix  " + path.stem)
            canvas.drawImage(ImageReader(image), (width-iw*scale)/2, (height-52-ih*scale)/2,
                             width=iw*scale, height=ih*scale, preserveAspectRatio=True)
            canvas.showPage()
            canvas.save()
            stream.seek(0)
            writer.add_page(PdfReader(stream).pages[0])
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with args.out.open("wb") as target:
        writer.write(target)
    result = PdfReader(args.out)
    assert len(result.pages) == len(body.pages) + len(files)
    print(f"Body pages: {len(body.pages)}; actual screenshot appendix pages: {len(files)}; total: {len(result.pages)}")
    print("Verify required evidence labels and fill student details before submission. Capture completeness is not inferred from the number of files.")


if __name__ == "__main__":
    main()
