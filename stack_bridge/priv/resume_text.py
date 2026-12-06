"""Extract bounded resume text without executing document macros or embedded content."""
import sys
import zipfile
import xml.etree.ElementTree as ET
from html.parser import HTMLParser

LIMIT = 24000

class TextHTML(HTMLParser):
    """Collect visible text nodes from exported HTML resumes."""
    def handle_data(self, data):
        """Append a text node to the bounded extraction buffer."""
        self.parts.append(data)

def extract(path, name):
    """Read common document containers; reject binary formats rather than guessing."""
    suffix = name.lower().rsplit('.', 1)[-1]
    if suffix == 'pdf':
        from pypdf import PdfReader
        reader = PdfReader(path)
        if len(reader.pages) > 40:
            raise ValueError('Too many pages')
        return '\n'.join((page.extract_text() or '') for page in reader.pages[:40])
    if suffix in ('docx', 'odt'):
        member = 'word/document.xml' if suffix == 'docx' else 'content.xml'
        with zipfile.ZipFile(path) as archive:
            if archive.getinfo(member).file_size > 2000000:
                raise ValueError('Document too large')
            root = ET.fromstring(archive.read(member))
            return ' '.join(root.itertext())
    with open(path, 'rb') as document:
        raw = document.read(2000001)
    if len(raw) > 2000000:
        raise ValueError('Document too large')
    text = raw.decode('utf-8-sig')
    if '\x00' in text:
        raise ValueError('Unsupported binary document')
    if suffix in ('html', 'htm'):
        parser = TextHTML()
        parser.parts = []
        parser.feed(text)
        text = ' '.join(parser.parts)
    return text

if __name__ == '__main__':
    try:
        result = extract(sys.argv[1], sys.argv[2]).strip()
        if not result or len(result.encode('utf-8')) > LIMIT:
            raise ValueError('No readable text')
        sys.stdout.buffer.write(result.encode('utf-8'))
    except Exception:
        sys.stderr.write('Cannot read this document. Export it as text, DOCX, ODT or a text-based PDF.')
        sys.exit(1)
