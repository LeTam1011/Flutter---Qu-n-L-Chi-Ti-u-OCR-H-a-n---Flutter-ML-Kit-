from pathlib import Path
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (
    BaseDocTemplate, Frame, PageTemplate, Paragraph, Spacer, Table, TableStyle,
    PageBreak, KeepTogether, Flowable
)

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'output' / 'pdf' / 'expense_lens_technical_report.pdf'
OUT.parent.mkdir(parents=True, exist_ok=True)

regular = Path('C:/Windows/Fonts/arial.ttf')
bold = Path('C:/Windows/Fonts/arialbd.ttf')
font = 'Helvetica'
font_bold = 'Helvetica-Bold'
if regular.exists() and bold.exists():
    pdfmetrics.registerFont(TTFont('ArialVN', str(regular)))
    pdfmetrics.registerFont(TTFont('ArialVN-Bold', str(bold)))
    font, font_bold = 'ArialVN', 'ArialVN-Bold'

GREEN = colors.HexColor('#1B7F5C')
MINT = colors.HexColor('#E5F5EC')
CREAM = colors.HexColor('#F7F4EC')
INK = colors.HexColor('#17211B')
ORANGE = colors.HexColor('#F08A5D')
BLUE = colors.HexColor('#4E79A7')


class ArchitectureDiagram(Flowable):
    def __init__(self, width=165*mm, height=55*mm):
        super().__init__(); self.width = width; self.height = height

    def draw(self):
        c = self.canv
        boxes = [
            (0, 31, 31, 16, 'Camera\n+ Crop'),
            (43, 31, 32, 16, 'ML Kit\n+ OCR'),
            (87, 31, 32, 16, 'Regex\n+ Parser'),
            (131, 31, 34, 16, 'Review\n+ Screen'),
            (43, 3, 38, 16, 'SQLite +\n+ image cache'),
            (102, 3, 43, 16, 'Dashboard +\n+ CustomPainter'),
        ]
        for x, y, w, h, label in boxes:
            c.setFillColor(MINT if y > 20 else CREAM)
            c.setStrokeColor(GREEN); c.setLineWidth(1.2)
            c.roundRect(x*mm, y*mm, w*mm, h*mm, 3*mm, fill=1)
            c.setFillColor(INK); c.setFont(font_bold, 8)
            lines = label.split('\n')
            for i, line in enumerate(lines): c.drawCentredString((x+w/2)*mm, (y+h/2+2-i*4)*mm, line)
        c.setStrokeColor(GREEN); c.setFillColor(GREEN)
        arrows = [((31,39),(43,39)), ((75,39),(87,39)), ((119,39),(131,39)), ((148,31),(73,19)), ((81,11),(102,11))]
        for (x1,y1),(x2,y2) in arrows:
            c.line(x1*mm,y1*mm,x2*mm,y2*mm)
            c.circle(x2*mm,y2*mm,1.2*mm,fill=1,stroke=0)


class PhoneMockup(Flowable):
    def __init__(self, title, variant, width=49*mm, height=92*mm):
        super().__init__(); self.title=title; self.variant=variant; self.width=width; self.height=height

    def draw(self):
        c=self.canv; w=self.width; h=self.height
        c.setFillColor(colors.white); c.setStrokeColor(INK); c.setLineWidth(1.5)
        c.roundRect(0,0,w,h,5*mm,fill=1)
        c.setFillColor(INK); c.roundRect(w*.35,h-4*mm,w*.3,2*mm,1*mm,fill=1,stroke=0)
        c.setFont(font_bold,7); c.setFillColor(INK); c.drawString(4*mm,h-10*mm,self.title)
        if self.variant == 0:
            c.setFillColor(MINT); c.roundRect(4*mm,h-39*mm,w-8*mm,25*mm,3*mm,fill=1,stroke=0)
            c.setFont(font,6); c.drawString(7*mm,h-20*mm,'Tong chi tieu')
            c.setFont(font_bold,10); c.drawString(7*mm,h-27*mm,'1.245.000 d')
            c.setStrokeColor(GREEN); c.setLineWidth(5); c.circle(w-14*mm,h-27*mm,7*mm,stroke=1,fill=0)
            for i in range(3):
                c.setFillColor(colors.HexColor('#F3F3F0')); c.roundRect(4*mm,h-(51+i*11)*mm,w-8*mm,8*mm,2*mm,fill=1,stroke=0)
        elif self.variant == 1:
            c.setFillColor(colors.HexColor('#27332D')); c.rect(3*mm,7*mm,w-6*mm,h-19*mm,fill=1,stroke=0)
            c.setStrokeColor(colors.white); c.setLineWidth(1); c.roundRect(8*mm,20*mm,w-16*mm,50*mm,2*mm,fill=0)
            c.setFillColor(colors.white); c.circle(w/2,12*mm,4*mm,fill=1,stroke=0)
            c.setFont(font,5.5); c.drawCentredString(w/2,74*mm,'Dat hoa don trong khung')
        else:
            c.setFillColor(CREAM); c.roundRect(4*mm,h-32*mm,w-8*mm,17*mm,2*mm,fill=1,stroke=0)
            labels=['Cua hang','Tong tien (VND)','Ngay giao dich','Danh muc']
            for i,label in enumerate(labels):
                y=h-(39+i*11)*mm; c.setFillColor(colors.HexColor('#F3F3F0')); c.roundRect(4*mm,y,w-8*mm,8*mm,2*mm,fill=1,stroke=0)
                c.setFillColor(INK); c.setFont(font,5.5); c.drawString(7*mm,y+3*mm,label)
            c.setFillColor(GREEN); c.roundRect(4*mm,6*mm,w-8*mm,9*mm,2*mm,fill=1,stroke=0)
            c.setFillColor(colors.white); c.setFont(font_bold,6); c.drawCentredString(w/2,9.5*mm,'Luu giao dich')


def header_footer(canvas, doc):
    canvas.saveState()
    canvas.setFillColor(GREEN); canvas.rect(0, A4[1]-8*mm, A4[0], 8*mm, fill=1, stroke=0)
    canvas.setFont(font, 8); canvas.setFillColor(colors.HexColor('#647069'))
    canvas.drawString(20*mm, 11*mm, 'Mini-Project 3 - Expense Lens')
    canvas.drawRightString(A4[0]-20*mm, 11*mm, f'{doc.page} / 3')
    canvas.restoreState()


styles = getSampleStyleSheet()
styles.add(ParagraphStyle(name='TitleVN', fontName=font_bold, fontSize=25, leading=30, textColor=INK, spaceAfter=8))
styles.add(ParagraphStyle(name='SubVN', fontName=font, fontSize=11, leading=16, textColor=colors.HexColor('#55615B')))
styles.add(ParagraphStyle(name='H1VN', fontName=font_bold, fontSize=16, leading=20, textColor=GREEN, spaceBefore=4, spaceAfter=8))
styles.add(ParagraphStyle(name='H2VN', fontName=font_bold, fontSize=11, leading=15, textColor=INK, spaceBefore=6, spaceAfter=4))
styles.add(ParagraphStyle(name='BodyVN', fontName=font, fontSize=9.2, leading=13.2, textColor=INK, spaceAfter=5))
styles.add(ParagraphStyle(name='SmallVN', fontName=font, fontSize=7.6, leading=10.5, textColor=colors.HexColor('#55615B')))
styles.add(ParagraphStyle(name='CenterVN', fontName=font, fontSize=8, leading=11, alignment=TA_CENTER, textColor=INK))

doc = BaseDocTemplate(str(OUT), pagesize=A4, leftMargin=20*mm, rightMargin=20*mm, topMargin=18*mm, bottomMargin=18*mm,
                      title='Expense Lens - Short Technical Report', author='Mini-Project 3')
frame = Frame(doc.leftMargin, doc.bottomMargin, doc.width, doc.height, id='normal')
doc.addPageTemplates(PageTemplate(id='report', frames=frame, onPage=header_footer))

story = []
story += [Spacer(1, 10*mm), Paragraph('EXPENSE LENS', styles['TitleVN']),
          Paragraph('OCR Expense Tracker & Receipt Parser', styles['SubVN']), Spacer(1, 5*mm)]
meta = Table([
    ['Nền tảng', 'Flutter 3.x / Dart 3 / Android API 24+'],
    ['AI & dữ liệu', 'Google ML Kit (on-device) / SQLite'],
    ['Phạm vi', 'Chụp - OCR - duyệt sửa - lưu - trực quan hóa'],
    ['Phiên bản', '1.0.0 - 27/11/2026'],
], colWidths=[38*mm, 120*mm])
meta.setStyle(TableStyle([('FONT',(0,0),(-1,-1),font,9),('FONT',(0,0),(0,-1),font_bold,9),('TEXTCOLOR',(0,0),(0,-1),GREEN),
                          ('BACKGROUND',(0,0),(-1,-1),CREAM),('GRID',(0,0),(-1,-1),.4,colors.HexColor('#D8DED9')),
                          ('BOX',(0,0),(-1,-1),.8,GREEN),('VALIGN',(0,0),(-1,-1),'MIDDLE'),('PADDING',(0,0),(-1,-1),7)]))
story += [meta, Spacer(1,7*mm), Paragraph('1. Bối cảnh và giải pháp', styles['H1VN']),
          Paragraph('Sinh viên và thủ quỹ câu lạc bộ thường phải nhập thủ công hóa đơn giấy. Expense Lens rút ngắn quy trình thành ba thao tác: chụp, kiểm tra và lưu. Ảnh cùng văn bản OCR được xử lý cục bộ, không phát sinh chi phí cloud và giảm rủi ro lộ dữ liệu chi tiêu.', styles['BodyVN']),
          Paragraph('Mục tiêu kỹ thuật', styles['H2VN']),
          Paragraph('Ứng dụng ưu tiên khả năng hoạt động ngoại tuyến, parser dễ giải thích, giao diện sửa sai rõ ràng và biểu đồ tự vẽ để chứng minh năng lực Flutter canvas. Ngưỡng dưới 100 ms cần được đo trên thiết bị nộp bài; báo cáo không khẳng định số đo khi chưa benchmark.', styles['BodyVN']),
          Spacer(1,4*mm), Paragraph('Luồng xử lý tổng quát', styles['H2VN']), ArchitectureDiagram(),
          Paragraph('Hình 1. Dòng dữ liệu từ camera đến dashboard; mọi thành phần chạy trong ứng dụng.', styles['CenterVN']), PageBreak()]

checks = [
    ('Camera capture', 'Đạt', 'Preview trực tiếp, flash, tap focus, khung căn chỉnh và crop native.'),
    ('OCR offline', 'Đạt', 'TextRecognizer Latin của ML Kit; không gọi API cloud.'),
    ('Regex heuristics', 'Đạt', 'Tổng tiền VND, 3 dạng ngày, tên cửa hàng và xếp hạng nhãn tổng.'),
    ('Review & edit', 'Đạt', 'Sửa cửa hàng, tiền, ngày, danh mục; kiểm tra dữ liệu trước lưu.'),
    ('Local persistence', 'Đạt', 'SQLite và ảnh receipt trong application documents/receipts.'),
    ('Categories', 'Đạt', 'Ăn uống, Học tập, Di chuyển, Thiết bị, Giải trí.'),
    ('CustomPainter', 'Đạt', 'Donut theo danh mục và bar chart 7 ngày, animation 900 ms.'),
    ('Tests & CI', 'Đạt', '3 unit tests parser; workflow analyze, test, build APK, release.'),
]
table_data = [['Hạng mục','Trạng thái','Bằng chứng triển khai']] + [list(x) for x in checks]
check_table = Table(table_data, colWidths=[40*mm,22*mm,96*mm], repeatRows=1)
check_table.setStyle(TableStyle([('FONT',(0,0),(-1,0),font_bold,8),('FONT',(0,1),(-1,-1),font,7.5),
    ('BACKGROUND',(0,0),(-1,0),GREEN),('TEXTCOLOR',(0,0),(-1,0),colors.white),('TEXTCOLOR',(1,1),(1,-1),GREEN),
    ('VALIGN',(0,0),(-1,-1),'TOP'),('GRID',(0,0),(-1,-1),.35,colors.HexColor('#CDD6D0')),('ROWBACKGROUNDS',(0,1),(-1,-1),[colors.white,CREAM]),
    ('LEFTPADDING',(0,0),(-1,-1),5),('RIGHTPADDING',(0,0),(-1,-1),5),('TOPPADDING',(0,0),(-1,-1),5),('BOTTOMPADDING',(0,0),(-1,-1),5)]))
story += [Paragraph('2. Feature checklist', styles['H1VN']), check_table, Spacer(1,5*mm),
          Paragraph('3. Thiết kế parser và lưu trữ', styles['H1VN']),
          Paragraph('<b>Tiền:</b> nhận dạng nhóm chữ số có dấu chấm, phẩy hoặc khoảng trắng; ưu tiên dòng chứa TỔNG CỘNG, THÀNH TIỀN, TOTAL, GRAND TOTAL hoặc PHẢI TRẢ. <b>Ngày:</b> hỗ trợ DD/MM/YYYY, DD-MM-YY và YYYY-MM-DD, đồng thời loại ngày không hợp lệ. <b>Cửa hàng:</b> chọn dòng chữ hợp lý trong 8 dòng đầu và loại nhiễu hóa đơn, MST, điện thoại, địa chỉ.', styles['BodyVN']),
          Paragraph('Bản ghi SQLite gồm merchant, amount (số nguyên VND), ISO date, category, receipt_path và raw_text. Ảnh crop được sao chép vào thư mục tài liệu của ứng dụng; danh sách đọc theo ngày giảm dần. Người dùng có thể vuốt để xóa.', styles['BodyVN']),
          Paragraph('4. Giao diện minh họa', styles['H1VN']),
          Table([[PhoneMockup('Dashboard',0), PhoneMockup('Camera',1), PhoneMockup('Review',2)]], colWidths=[55*mm]*3,
                style=[('VALIGN',(0,0),(-1,-1),'TOP'),('ALIGN',(0,0),(-1,-1),'CENTER')]),
          Paragraph('Hình 2. Minh họa ba màn hình chính; ảnh chụp thực tế cần bổ sung từ thiết bị vào video demo.', styles['CenterVN']), PageBreak()]

story += [Paragraph('5. Kiểm thử và đánh giá', styles['H1VN']),
          Paragraph('Unit test bao phủ hóa đơn tiếng Việt dùng dấu chấm, hóa đơn có số MST lớn hơn tổng tiền và trường hợp OCR không có cấu trúc. Trước khi phát hành, pipeline chạy flutter analyze, flutter test và flutter build apk --release. Kiểm thử thiết bị cần xác nhận quyền camera, flash, crop, OCR ở chế độ máy bay, cache thumbnail và dữ liệu còn tồn tại sau khi khởi động lại.', styles['BodyVN'])]
test_matrix = Table([
    ['Kịch bản','Kỳ vọng'],
    ['70.000 đ + nhãn TỔNG CỘNG','amount = 70000'],
    ['MST 0312345678 và Total 150,000','chọn 150000, không chọn MST'],
    ['Ngày 21/11/2026','DateTime(2026, 11, 21)'],
    ['OCR rỗng hoặc nhiễu','fallback an toàn, bắt buộc sửa trước lưu'],
    ['Không có mạng','OCR, SQLite và biểu đồ vẫn hoạt động'],
], colWidths=[78*mm,80*mm])
test_matrix.setStyle(TableStyle([('FONT',(0,0),(-1,0),font_bold,8),('FONT',(0,1),(-1,-1),font,8),('BACKGROUND',(0,0),(-1,0),MINT),
                                  ('GRID',(0,0),(-1,-1),.4,colors.HexColor('#CDD6D0')),('PADDING',(0,0),(-1,-1),6)]))
story += [test_matrix, Spacer(1,6*mm), Paragraph('6. Hạn chế và hướng phát triển', styles['H1VN']),
          Paragraph('OCR có thể sai khi giấy nhăn, ảnh mờ, chữ nhiệt bị phai hoặc bố cục lạ. Parser hiện dùng heuristic chung thay vì mô hình phân loại merchant. Phiên bản tiếp theo có thể thêm xoay ảnh tự động, phát hiện biên hóa đơn, parser theo mẫu cửa hàng, xuất CSV, ngân sách tháng và mã hóa bản sao lưu.', styles['BodyVN']),
          Paragraph('7. Hướng dẫn nộp bài', styles['H1VN']),
          Paragraph('Repository đã kèm README, mã nguồn module hóa và GitHub Actions. Để có đủ ba deliverable, sinh viên cần: (1) push repository lên GitHub public; (2) tạo tag v1.0.0 để workflow sinh app-release.apk và gắn vào Release; (3) quay video 2-3 phút theo demo script trong README rồi điền URL công khai. Không đưa khóa ký hoặc mật khẩu vào repository.', styles['BodyVN']),
          Spacer(1,4*mm), Paragraph('Tài liệu tham khảo', styles['H2VN']),
          Paragraph('Flutter camera: https://pub.dev/packages/camera<br/>Google ML Kit text recognition: https://pub.dev/packages/google_mlkit_text_recognition<br/>SQLite for Flutter: https://pub.dev/packages/sqflite<br/>Flutter CustomPainter API: https://api.flutter.dev/flutter/rendering/CustomPainter-class.html', styles['SmallVN']),
          Spacer(1,8*mm)]
summary = Table([[
    Paragraph('KẾT QUẢ', ParagraphStyle(name='ResultLabel', parent=styles['SmallVN'], fontName=font_bold, textColor=GREEN)),
    Paragraph('Ứng dụng đáp ứng toàn bộ chức năng cốt lõi ở mức mã nguồn. APK, URL GitHub và video cần được sinh/publish bằng tài khoản của người nộp.', styles['SmallVN']),
]], colWidths=[30*mm,128*mm])
summary.setStyle(TableStyle([('FONT',(0,0),(0,0),font_bold,8),('FONT',(1,0),(1,0),font,8),('BACKGROUND',(0,0),(-1,-1),CREAM),
                             ('BOX',(0,0),(-1,-1),1,GREEN),('TEXTCOLOR',(0,0),(0,0),GREEN),('VALIGN',(0,0),(-1,-1),'MIDDLE'),('PADDING',(0,0),(-1,-1),8)]))
story.append(summary)

doc.build(story)
print(OUT)
