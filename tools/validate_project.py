from pathlib import Path
import xml.etree.ElementTree as ET

import yaml
from pypdf import PdfReader

root = Path(__file__).resolve().parents[1]
yaml.safe_load((root / 'pubspec.yaml').read_text(encoding='utf-8'))
yaml.safe_load((root / '.github/workflows/android-release.yml').read_text(encoding='utf-8'))

xml_files = list((root / 'android').glob('**/*.xml'))
for xml_file in xml_files:
    ET.parse(xml_file)

dart_files = list((root / 'lib').glob('**/*.dart')) + list((root / 'test').glob('**/*.dart'))
missing_imports = []
for dart_file in dart_files:
    for line in dart_file.read_text(encoding='utf-8').splitlines():
        stripped = line.strip()
        if not stripped.startswith('import') or "'../" not in stripped:
            continue
        relative_path = stripped.split("'")[1]
        if not (dart_file.parent / relative_path).resolve().exists():
            missing_imports.append((str(dart_file.relative_to(root)), relative_path))

pdf = PdfReader(root / 'output/pdf/expense_lens_technical_report.pdf')
assert len(pdf.pages) == 3, 'The report must contain exactly three pages.'
assert not missing_imports, f'Missing relative imports: {missing_imports}'
assert len(dart_files) >= 10, 'Expected modular Dart source files.'

print(f'YAML OK; XML files: {len(xml_files)}')
print(f'Dart files: {len(dart_files)}; missing relative imports: 0')
print(f'PDF pages: {len(pdf.pages)}; extracted characters: {sum(len(p.extract_text() or "") for p in pdf.pages)}')
