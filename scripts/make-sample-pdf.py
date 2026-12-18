#!/usr/bin/env python3
"""Write examples/herm-os-sample.pdf: a real one-page PDF with known text.

It exists so the image can prove, inside itself, that HERM AI can read a PDF: the
self-test extracts this text with the installed reader and checks for the words
below. Hand-written bytes, no dependency on a PDF library at build time.
"""
import os

TEXT = "HERM OS PDF reader test 42"

objects = [
    "<< /Type /Catalog /Pages 2 0 R >>",
    "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
    "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 360 180] /Contents 4 0 R "
    "/Resources << /Font << /F1 5 0 R >> >> >>",
    None,  # the content stream, built below
    "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
]
stream = ("BT /F1 16 Tf 24 110 Td (%s) Tj ET\n" % TEXT).encode("latin-1")
objects[3] = ("<< /Length %d >>\nstream\n" % len(stream)).encode() + stream + b"endstream"

out = bytearray(b"%PDF-1.4\n")
offsets = []
for number, body in enumerate(objects, start=1):
    offsets.append(len(out))
    if isinstance(body, str):
        body = body.encode("latin-1")
    out += b"%d 0 obj\n" % number + body + b"\nendobj\n"

xref_at = len(out)
out += b"xref\n0 %d\n" % (len(objects) + 1)
out += b"0000000000 65535 f \n"
for offset in offsets:
    out += b"%010d 00000 n \n" % offset
out += b"trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n" % (len(objects) + 1, xref_at)

here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
path = os.path.join(here, "examples", "herm-os-sample.pdf")
os.makedirs(os.path.dirname(path), exist_ok=True)
with open(path, "wb") as handle:
    handle.write(out)
print("wrote %s (%d bytes)" % (path, len(out)))
