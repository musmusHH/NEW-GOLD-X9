# -*- coding: utf-8 -*-
import sys, json
sys.path.insert(0, '/home/user/NEW-GOLD-X9/tools')
from pdfkit_x9 import *
from reportlab.platypus import NextPageTemplate, Frame, PageTemplate, CondPageBreak
from reportlab.lib.units import mm
from reportlab.lib import colors

M = json.load(open(BASE + '/build/metrics.json'))
NET   = M['net']; PF = M['pf']; WR = M['wr']; AW = M['avg_win']; AL = M['avg_loss']
DD    = M['max_dd']; DDP = M['max_dd_pct']; REC = M['recovery_factor']
BE    = M['be_wr']; N = M['n']; EXP = M['expectancy']
LOSSES = M['losses']; WINS = M['wins']
A = dict(net=2057.65, pf=1.30, wr=89.4, avg_l=37.54, dd=565.31, ddp=28.8, rec=3.64,
         worst=143.26, n=1750, hold=3.28, be=86.7)

def money(v, sign=False):
    return (f"+${v:,.2f}" if (sign and v >= 0) else f"-${abs(v):,.2f}" if v < 0 else f"${v:,.2f}")

def cover_bg(c, doc):
    w, h = A4
    c.setFillColor(colors.HexColor('#0b1220')); c.rect(0, 0, w, h, stroke=0, fill=1)
    c.setFillColor(colors.HexColor('#0d2b29')); c.rect(0, h*0.50, w, h*0.50, stroke=0, fill=1)
    c.setFillColor(TEAL); c.rect(0, h*0.50-3, w, 3, stroke=0, fill=1)
    c.setFillColor(colors.HexColor('#12363a'))
    c.circle(w*0.86, h*0.72, 46*mm, stroke=1, fill=0)
    c.circle(w*0.86, h*0.72, 62*mm, stroke=1, fill=0)

def build(lang):
    out_path = BASE + ('/Gold_X9_Analysis_AR.pdf' if lang == 'ar' else '/Gold_X9_Analysis_EN.pdf')
    st = styles(lang)
    doc = Doc(out_path, lang, 'Gold X9 - Performance Analysis' if lang=='en' else 'Gold X9 - تحليل الأداء')
    tw = doc.width
    cover_frame = Frame(18*mm, 18*mm, A4[0]-36*mm, A4[1]-36*mm, id='c')
    doc.addPageTemplates([
        PageTemplate(id='cover', frames=[cover_frame], onPage=cover_bg),
        PageTemplate(id='body', frames=[Frame(doc.leftMargin, doc.bottomMargin, doc.width, doc.height, id='n')], onPage=doc.deco)])

    W = lambda t: ParagraphStyle('w', fontName='Helvetica' if lang=='en' else 'Amiri',
                                 fontSize=9.5 if lang=='en' else 11, leading=15,
                                 textColor=colors.HexColor('#94a3b8'),
                                 alignment=TA_LEFT if lang=='en' else TA_RIGHT)
    WT = lambda sz, col, bold=False: ParagraphStyle('wt', fontName=('Helvetica-Bold' if bold else 'Helvetica') if lang=='en' else ('Amiri-Bold' if bold else 'Amiri'),
                                 fontSize=sz, leading=sz*1.28, textColor=col,
                                 alignment=TA_LEFT if lang=='en' else TA_RIGHT)
    s = []
    # ---------------- COVER ----------------
    s.append(Spacer(1, 24*mm))
    kick = 'PERFORMANCE ANALYSIS REPORT' if lang=='en' else ar('تقرير تحليل الأداء')
    kst = WT(9, TEAL)
    if lang == 'ar':
        kst = ParagraphStyle('kc', parent=kst, alignment=TA_LEFT)
    s.append(Paragraph(kick, kst))
    s.append(Spacer(1, 5*mm))
    s.append(Paragraph('GOLD X9', WT(42, colors.white, True)))
    s.append(Spacer(1, 3*mm))
    s.append(Paragraph('XAUUSDr  &middot;  M15  &middot;  Exness  &middot;  2026.01.05 - 2026.11.27', WT(10.5, colors.HexColor('#cbd5e1'))))
    s.append(Spacer(1, 11*mm))
    s.append(Table([['']], colWidths=[46*mm], rowHeights=[0.9], style=TableStyle([('BACKGROUND',(0,0),(-1,-1),TEAL)])))
    s.append(Spacer(1, 12*mm))
    labs = (['NET PROFIT','PROFIT FACTOR','CLOSED TRADES','MAX DRAWDOWN'] if lang=='en'
            else [ar('صافي الربح'), ar('معامل الربح'), ar('الصفقات المغلقة'), ar('أقصى تراجع')])
    vals = [f'+${NET:,.2f}', f'{PF:.2f}', f'{N:,}', f'{DDP:.1f}%']
    cols = ['#5eead4','#5eead4','#e2e8f0','#fca5a5']
    cells = []
    for v, l, c in zip(vals, labs, cols):
        cells.append([Paragraph(f'<font color="{c}">{v}</font>', WT(15, colors.white, True)),
                      Paragraph(l, WT(7.5, colors.HexColor('#94a3b8')))])
    if lang == 'ar':
        cells = cells[::-1]
    grid = Table([[c[0] for c in cells], [c[1] for c in cells]], colWidths=[43*mm]*4)
    grid.setStyle(TableStyle([('VALIGN',(0,0),(-1,-1),'BOTTOM'),
                              ('TOPPADDING',(0,0),(-1,0),0),('BOTTOMPADDING',(0,0),(-1,0),1),
                              ('TOPPADDING',(0,1),(-1,1),2),('BOTTOMPADDING',(0,1),(-1,1),0),
                              ('LEFTPADDING',(0,0),(-1,-1),0)]))
    s.append(grid)
    s.append(Spacer(1, 6*mm))
    cfg = ('Configuration: hard money stop $14  -  S9 disabled  -  pending expiry 4h  -  0.01 fixed lot'
           if lang=='en' else ar('الإعدادات: إيقاف نقدي 14 دولار  -  تعطيل S9  -  صلاحية الأوامر 4 ساعات  -  حجم ثابت 0.01'))
    s.append(Paragraph(cfg, WT(9, colors.HexColor('#94a3b8'))))
    s.append(Spacer(1, 45*mm))
    note = ('Built from the EA trade ledger (1,875 rows) exported by the Gold X9 v5.18 HTML report'
            if lang=='en' else ar('أُعد من سجل الصفقات الكامل (1,875 صفقة) المصدَّر من تقرير Gold X9 نسخة 5.18'))
    s.append(Paragraph(note, WT(8.5, colors.HexColor('#64748b'))))
    s.append(NextPageTemplate('body'))
    s.append(PageBreak())
    s += summary(lang, st)
    s += config(lang, st)
    s += performance(lang, st)
    s += monthly(lang, st)
    s += strategies(lang, st)
    s += risk(lang, st)
    s += timing(lang, st)
    s += robustness(lang, st)
    s += comparison(lang, st)
    s += findings(lang, st)
    s += actions(lang, st)
    s += method(lang, st)
    return s, doc, st, tw

# ============================ TEXT TABLES ============================
def T(en, a):
    return en if LANG_EN else ar(a)

LANG_EN = True
def setlang(x):
    global LANG_EN
    LANG_EN = (x == 'en')

def para(txt, st, lang, style=None):
    sty = style or st['body']
    if lang == 'en':
        return Paragraph(txt, sty)
    body = shape_lines(txt, sty.fontName, sty.fontSize, 172*mm)
    return Paragraph(body, sty)

# ============================ 1. SUMMARY ============================
def summary(lang, st):
    setlang(lang)
    out = []
    out += section(1, 'Executive summary' if lang=='en' else 'الملخص التنفيذي', st, lang)
    out.append(callout(
        'Verdict: the $14 money stop is the single best change so far'
        if lang=='en' else 'الحكم: الإيقاف النقدي عند 14 دولارًا هو أفضل تغيير حتى الآن',
        ('Net profit held at 94.7% of the previous run while maximum drawdown fell by 64% and the worst single '
         'loss fell by 86%. The system now loses small and often instead of rarely and enormously - which is exactly '
         'what a 76% win-rate engine needs.'
         if lang=='en' else
         'استقر صافي الربح عند 94.7% من نتائج التشغيل السابق في حين انخفض أقصى تراجع بنسبة 64% وانخفضت أسوأ خسارة مفردة '
         'بنسبة 86%. أصبح النظام يخسر مبالغ صغيرة ومتكررة بدلًا من خسائر نادرة وضخمة، وهذا بالتحديد ما يحتاجه نظام '
         'يعتمد على نسبة نجاح 76%.'),
        st, lang, 'good'))
    out.append(Spacer(1, 7))
    out.append(para(
        'This report analyses 1,875 closed trades produced by the Gold X9 EA on XAUUSDr (M15) between 5 January and '
        '27 November 2026, under the configuration you ran: fixed 0.01 lots, a hard $14 per-trade money stop, '
        'strategy S9 disabled, pending-order expiry reduced to 4 hours and 30 points of slippage. The data comes from '
        'the EA\'s own trade ledger (CSV), the same ledger that produced the HTML report, so every number below is '
        'auditable trade by trade.'
        if lang=='en' else
        'يحلل هذا التقرير 1,875 صفقة مغلقة أنتجها إكسبرت Gold X9 على الزوج XAUUSDr (إطار 15 دقيقة) في الفترة من '
        '5 يناير إلى 27 نوفمبر 2026، وفق الإعدادات التي شغّلت بها الاختبار: حجم ثابت 0.01 لوت، إيقاف نقدي صارم عند '
        '14 دولارًا للصفقة، تعطيل الاستراتيجية S9، تقليص صلاحية الأوامر المعلقة إلى 4 ساعات، وانزلاق 30 نقطة. '
        'البيانات مستخرجة من سجل صفقات الإكسبرت (ملف CSV) وهو نفس السجل الذي بُني منه تقرير HTML، لذا فإن كل رقم '
        'في هذا التقرير قابل للتدقيق صفقة بصفقة.', st, lang))
    out.append(Spacer(1, 4))
    items = [
        ('Drawdown cut by 64%: from $565 (28.8%) to $203 (22.0%) - the recovery factor improved from 3.64 to 9.60.',
         'انخفاض التراجع بنسبة 64%: من 565 دولارًا (28.8%) إلى 203 دولارات (22.0%)، وتحسّن معامل الاسترداد من 3.64 إلى 9.60.'),
        ('The tail is gone: the worst trade was -$143 before, -$20.60 now; average loss fell from $37.54 to $14.02.',
         'اختفت المخاطرة الذيلية: أسوأ صفقة كانت -143 دولارًا سابقًا وأصبحت -20.60 دولارًا، ومتوسط الخسارة انخفض من 37.54 إلى 14.02 دولارًا.'),
        ('The cost is win rate: 89.4% -> 76.3%, because the stop converts "wait for the bounce" trades into realised losses.',
         'الثمن كان في نسبة النجاح: من 89.4% إلى 76.3%، لأن الإيقاف يحوّل صفقات "انتظار الارتداد" إلى خسائر محققة.'),
        ('Safety margin improved anyway: breakeven win rate dropped from 86.7% to 71.1%, so you now run 5.2 points above breakeven instead of 2.7.',
         'هامش الأمان تحسّن رغم ذلك: نسبة النجاح المطلوبة للتعادل انخفضت من 86.7% إلى 71.1%، أي أنك تعمل الآن أعلى من نقطة التعادل بـ 5.2 نقطة بدلًا من 2.7.'),
        ('Concentration is under control: the five best trades are only 12.9% of net profit (previously one trade was 46%).',
         'التركّز أصبح تحت السيطرة: أفضل خمس صفقات تمثل 12.9% فقط من صافي الربح (سابقًا كانت صفقة واحدة تمثل 46%).'),
        ('Two losses escaped the $14 cap (-$20.60 and -$16.55): a market-order stop cannot guarantee a price during fast moves.',
         'خسرتان تجاوزتا سقف 14 دولارًا (-20.60 و-16.55 دولارًا): الإيقاف بأمر سوقي لا يضمن السعر أثناء الحركات السريعة.'),
    ]
    out += bullets([e for e, _ in items] if lang=='en' else [a for _, a in items], st, lang)
    out.append(Spacer(1, 8))
    out.append(kpi_grid([
        (f'+${NET:,.0f}', 'NET PROFIT' if lang=='en' else 'صافي الربح', '#059669'),
        (f'{PF:.2f}', 'PROFIT FACTOR' if lang=='en' else 'معامل الربح', '#0f766e'),
        (f'{WR:.1f}%', 'WIN RATE' if lang=='en' else 'نسبة النجاح', '#0f766e'),
        (f'${DD:,.0f}', 'MAX DRAWDOWN' if lang=='en' else 'أقصى تراجع', '#dc2626'),
    ], st, lang=lang))
    out.append(Spacer(1, 4))
    out.append(kpi_grid([
        (f'{N:,}', 'TRADES' if lang=='en' else 'الصفقات', '#0f172a'),
        (f'${AW:.2f} / ${AL:.2f}', 'AVG WIN / AVG LOSS' if lang=='en' else 'متوسط الربح / الخسارة', '#0f172a'),
        (f'{REC:.1f}', 'RECOVERY FACTOR' if lang=='en' else 'معامل الاسترداد', '#059669'),
        (f'{BE:.1f}%', 'BREAKEVEN WIN RATE' if lang=='en' else 'نسبة نجاح التعادل', '#b45309'),
    ], st, lang=lang))
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 2. CONFIG ============================
def config(lang, st):
    setlang(lang)
    out = []
    out += section(2, 'Test configuration & data integrity' if lang=='en' else 'إعدادات الاختبار وسلامة البيانات', st, lang)
    out.append(para(
        'The table below is what the EA itself recorded in the report header ("ACTIVE FILTERS"), so there is no '
        'ambiguity about which build produced these numbers.'
        if lang=='en' else
        'الجدول التالي هو ما سجّله الإكسبرت نفسه في رأس التقرير (خانة "الفلاتر النشطة")، لذا لا يوجد أي التباس حول '
        'النسخة التي أنتجت هذه الأرقام.', st, lang))
    rows = [
        ('Symbol / timeframe' if lang=='en' else 'الزوج / الإطار الزمني', 'XAUUSDr  ·  M15'),
        ('Broker / currency' if lang=='en' else 'الوسيط / العملة', 'Exness Technologies  ·  USD'),
        ('Test period' if lang=='en' else 'فترة الاختبار', '2026.01.05 01:05  →  2026.11.27 02:06'),
        ('Lot size' if lang=='en' else 'حجم العقد', '0.01 fixed  (max lot used: 0.01)'),
        ('Magic numbers' if lang=='en' else 'أرقام السحر', '909090 + 1..9'),
        ('Hard money stop' if lang=='en' else 'الإيقاف النقدي الصارم', '<font color="#dc2626"><b>$14.00 per trade</b></font>'),
        ('Disabled strategies' if lang=='en' else 'الاستراتيجيات المعطلة', 'S9  (all others active)'),
        ('Blocked entry hours' if lang=='en' else 'ساعات الدخول المحظورة', 'none' if lang=='en' else 'لا شيء'),
        ('Pending order expiry' if lang=='en' else 'صلاحية الأوامر المعلقة', '4.0 h'),
        ('Max slippage / spread' if lang=='en' else 'أقصى انزلاق / سبريد', '30 pts  /  100 pts'),
        ('DD guards' if lang=='en' else 'حدود التراجع', '10% daily  ·  50% total'),
        ('Frequency profile' if lang=='en' else 'ملف التكرار', 'VERY HIGH (9 strategies, S9 filtered out)'),
    ]
    heads = ['Parameter', 'Value'] if lang=='en' else ['المعامل', 'القيمة']
    out.append(data_table(heads, rows, st, lang, [58*mm, 106*mm]))
    out.append(Spacer(1, 7))
    out += section(2.1 if False else 3, 'Data integrity' if lang=='en' else 'سلامة البيانات', st, lang)
    drows = [
        ('History orders scanned' if lang=='en' else 'أوامر التاريخ المفحوصة', '11,326'),
        ('EA closed trades used' if lang=='en' else 'صفقات الإكسبرت المستخدمة', '<b>1,875</b>'),
        ('Cancelled / expired pendings' if lang=='en' else 'أوامر معلقة ملغاة أو منتهية', '<font color="#dc2626">9,451  (83.4%)</font>'),
        ('Excluded: other symbol / other magic' if lang=='en' else 'مستبعد: زوج آخر / سحر آخر', '0  /  0'),
        ('CSV rows vs report trades' if lang=='en' else 'صفوف CSV مقابل صفقات التقرير', '1,875  =  1,875  ✔'),
        ('Total volume traded' if lang=='en' else 'إجمالي الحجم المتداول', '18.75 lots'),
    ]
    out.append(data_table(['Check', 'Result'] if lang=='en' else ['الفحص', 'النتيجة'], drows, st, lang, [70*mm, 94*mm]))
    out.append(Spacer(1, 6))
    out.append(callout(
        'Why 83% of orders never fill' if lang=='en' else 'لماذا لا تُنفَّذ 83% من الأوامر',
        ('9,451 of 11,326 orders expired without a fill. With the expiry shortened to 4 hours this number grew: the EA '
         'keeps placing pending orders at prices the market does not revisit. It costs no commission, but it means the '
         'entry logic is far less selective than it looks - the real decision is being made by the filter, not by the setup.'
         if lang=='en' else
         'انتهت 9,451 من أصل 11,326 أمرًا دون تنفيذ. وبعد تقليص الصلاحية إلى 4 ساعات ارتفع هذا الرقم: الإكسبرت يواصل '
         'وضع أوامر معلقة عند أسعار لا يعود إليها السوق. لا تكلّف عمولة، لكنها تعني أن منطق الدخول أقل انتقائية بكثير '
         'مما يبدو، وأن الفلتر هو من يتخذ القرار الفعلي لا نموذج الدخول نفسه.'),
        st, lang, 'warn'))
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 3. PERFORMANCE ============================
def performance(lang, st):
    setlang(lang)
    out = []
    out += section(4, 'Performance overview' if lang=='en' else 'نظرة عامة على الأداء', st, lang)
    out.append(para(
        'The equity curve rises almost monotonically for the first quarter, then spends April-June digesting that move: '
        'the equity peaked at +$1,124 on 2 April, fell to +$921 by 27 May and only recovered on 15 June - 74 days '
        'underwater. After that the curve climbs again and ends at +$1,949.'
        if lang=='en' else
        'يرتفع منحنى حقوق الملكية بشكل شبه منتظم خلال الربع الأول، ثم يقضي الفترة من أبريل إلى يونيو في هضم تلك الحركة: '
        'بلغت القمة +1,124 دولارًا في 2 أبريل، ثم انخفضت إلى +921 دولارًا بحلول 27 مايو، ولم تتعافَ إلا في 15 يونيو، '
        'أي 74 يومًا تحت الماء. بعد ذلك يعاود المنحنى الصعود وينتهي عند +1,949 دولارًا.', st, lang))
    out += img(CH+'equity.png', 172, st, 'Equity curve - cumulative closed-trade profit (start $200)' if lang=='en' else 'منحنى حقوق الملكية - الأرباح المتراكمة للصفقات المغلقة (بداية 200 دولار)')
    out += img(CH+'drawdown.png', 172, st, 'Underwater curve - depth of drawdown from the running peak' if lang=='en' else 'منحنى التراجع - عمق الهبوط من أعلى قمة مسجلة')
    rows = [
        ('Net profit' if lang=='en' else 'صافي الربح', f'<b class="p">+${NET:,.2f}</b>', 'Gross profit' if lang=='en' else 'إجمالي الربح', f'${M["gp"]:,.2f}'),
        ('Return on start' if lang=='en' else 'العائد على رأس المال', f'+{NET/200*100:,.0f}%', 'Gross loss' if lang=='en' else 'إجمالي الخسارة', f'-${M["gl"]:,.2f}'),
        ('Profit factor' if lang=='en' else 'معامل الربح', f'{PF:.2f}', 'Expectancy / trade' if lang=='en' else 'التوقع لكل صفقة', f'+${EXP:,.2f}'),
        ('Win rate' if lang=='en' else 'نسبة النجاح', f'{WR:.1f}%  ({WINS}/{LOSSES})', 'Payoff ratio' if lang=='en' else 'نسبة العائد/الخسارة', f'{M["payoff"]:.2f}'),
        ('Max drawdown' if lang=='en' else 'أقصى تراجع', f'${DD:,.2f}  ({DDP:.2f}%)', 'Recovery factor' if lang=='en' else 'معامل الاسترداد', f'{REC:.2f}'),
        ('Largest win / loss' if lang=='en' else 'أكبر ربح / خسارة', f'+${M["largest_win"]:.2f} / -${abs(M["largest_loss"]):.2f}', 'Max streak W / L' if lang=='en' else 'أطول سلسلة ربح / خسارة', f'{M["max_streak_w"]} / {M["max_streak_l"]}'),
        ('Average hold' if lang=='en' else 'متوسط مدة الصفقة', f'{M["avg_hold_min"]:.0f} min', 'Trading days' if lang=='en' else 'أيام التداول', f'{M["days"]}'),
        ('Long / short' if lang=='en' else 'شراء / بيع', f'{M["long_n"]} / {M["short_n"]}', 'Long / short WR' if lang=='en' else 'نسبة نجاح الشراء / البيع', f'{M["long_wr"]:.1f}% / {M["short_wr"]:.1f}%'),
    ]
    hdr = ['Metric','Value','Metric','Value'] if lang=='en' else ['المؤشر','القيمة','المؤشر','القيمة']
    out.append(data_table(hdr, rows, st, lang, [34*mm, 50*mm, 34*mm, 46*mm]))
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 4. MONTHLY ============================
def monthly(lang, st):
    setlang(lang)
    out = []
    out += section(5, 'Monthly performance' if lang=='en' else 'الأداء الشهري', st, lang)
    out += img(CH+'monthly.png', 172, st, 'Monthly net profit' if lang=='en' else 'صافي الربح الشهري')
    mo = M['monthly']; eq = 200.0
    rows = []
    MON = {'01':('Jan','يناير'),'02':('Feb','فبراير'),'03':('Mar','مارس'),'04':('Apr','أبريل'),
           '05':('May','مايو'),'06':('Jun','يونيو'),'07':('Jul','يوليو'),'08':('Aug','أغسطس'),
           '09':('Sep','سبتمبر'),'10':('Oct','أكتوبر'),'11':('Nov','نوفمبر')}
    for m in mo:
        eq += m['net']
        name = MON[m['ym'][5:7]][0 if lang=='en' else 1]
        col = '#059669' if m['net'] >= 0 else '#dc2626'
        rows.append((name, f"{m['trades']}", f"<font color='{col}'><b>{'+' if m['net']>=0 else ''}{m['net']:,.2f}</b></font>",
                     f"{m['wr']:.0f}%", f"${eq:,.0f}"))
    hdr = ['Month','Trades','Net','Win %','Equity'] if lang=='en' else ['الشهر','الصفقات','الصافي','نسبة النجاح','حقوق الملكية']
    out.append(data_table(hdr, rows, st, lang, [32*mm, 28*mm, 42*mm, 32*mm, 38*mm]))
    out.append(Spacer(1, 6))
    out.append(callout(
        '9 positive months, 2 negative, and one long drawdown' if lang=='en' else '9 أشهر رابحة وشهران خاسران وتراجع طويل',
        ('January (+$556) and August (+$377) carried the year; October (-$93) and April (-$9) were the only losing months. '
         'The important detail is not the count but the shape: the Apr-Jun drawdown lasted 74 days and gave back $203 - '
         'a third of what was made in Q1. Any live account must be able to sit through a 2.5-month flat period.'
         if lang=='en' else
         'كان يناير (+556 دولارًا) وأغسطس (+377 دولارًا) هما محرك السنة، بينما كان أكتوبر (-93 دولارًا) وأبريل (-9 دولارات) '
         'الشهرين الخاسرين الوحيدين. التفصيل المهم ليس العدد بل الشكل: تراجع أبريل-يونيو استمر 74 يومًا وأعاد 203 دولارات، '
         'أي ثلث ما تحقق في الربع الأول. يجب أن يتحمل أي حساب حقيقي فترة ثبات تمتد شهرين ونصف.'), st, lang, 'info'))
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 5. STRATEGIES ============================
def strategies(lang, st):
    setlang(lang)
    out = []
    out += section(6, 'Strategy breakdown' if lang=='en' else 'تفصيل الاستراتيجيات', st, lang)
    out += img(CH+'strategy.png', 150, st, 'Net profit and profit factor per strategy' if lang=='en' else 'صافي الربح ومعامل الربح لكل استراتيجية')
    rows = []
    for x in M['strat']:
        col = '#059669' if x['net'] >= 0 else '#dc2626'
        rows.append((x['name'], f"{x['trades']}", f"<font color='{col}'><b>{'+' if x['net']>=0 else ''}{x['net']:,.0f}</b></font>",
                     f"{x['wr']:.1f}%", f"{x['pf']:.2f}", f"${x['dd']:,.0f}", f"-${abs(x['worst']):.2f}"))
    hdr = ['Strat','Trades','Net $','Win %','PF','Max DD','Worst'] if lang=='en' else ['الاستراتيجية','الصفقات','الصافي','نسبة النجاح','م.الربح','أقصى تراجع','أسوأ صفقة']
    out.append(data_table(hdr, rows, st, lang, [24*mm, 22*mm, 28*mm, 24*mm, 20*mm, 28*mm, 26*mm]))
    out.append(Spacer(1, 6))
    items_en = [
        'S6 is the quality engine: +$608 on 311 trades with PF 1.77 and only $71 of strategy-level drawdown.',
        'S8 produces the most trades (613) but the thinnest edge (PF 1.20) and the second-largest drawdown ($204).',
        'S2 and S4 together lose $133 with PF 0.81 and 0.92 - they are the only two strategies that destroy value.',
        'Turning S9 off was correct: in the previous run it lost $198 over 351 trades while being the most active strategy.',
        'Disabling S2 + S4 would have raised net profit to roughly $2,082 with 340 fewer trades and a cleaner curve.',
    ]
    items_ar = [
        'الاستراتيجية S6 هي محرك الجودة: +608 دولارات من 311 صفقة بمعامل ربح 1.77 وتراجع لا يتجاوز 71 دولارًا.',
        'الاستراتيجية S8 تنتج أكبر عدد صفقات (613) لكن بأضعف ميزة (معامل ربح 1.20) وثاني أكبر تراجع (204 دولارات).',
        'الاستراتيجيتان S2 و S4 تخسران معًا 133 دولارًا بمعامل ربح 0.81 و0.92، وهما الوحيدتان اللتان تدمّران القيمة.',
        'كان تعطيل S9 قرارًا صحيحًا: في التشغيل السابق خسرت 198 دولارًا على 351 صفقة رغم أنها كانت الأكثر نشاطًا.',
        'تعطيل S2 و S4 كان سيرفع صافي الربح إلى نحو 2,082 دولارًا مع 340 صفقة أقل ومنحنى أنظف.',
    ]
    out += bullets(items_en if lang=='en' else items_ar, st, lang)
    out.append(Spacer(1, 6))
    out += img(CH+'strat_lines.png', 168, st, 'Cumulative P/L per strategy - S2 and S4 never recover' if lang=='en' else 'الربح التراكمي لكل استراتيجية - S2 و S4 لا تتعافيان أبدًا')
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 6. RISK ============================
def risk(lang, st):
    setlang(lang)
    out = []
    out += section(7, 'Risk analysis' if lang=='en' else 'تحليل المخاطر', st, lang)
    out.append(para(
        'This is where the money stop changes the character of the system. Before, losses were rare but enormous '
        '(average $37.54, worst $143). Now 99.3% of all losses sit between $10 and $25, with an average of $14.02.'
        if lang=='en' else
        'هنا يغيّر الإيقاف النقدي طبيعة النظام. سابقًا كانت الخسائر نادرة لكن ضخمة (متوسط 37.54 دولارًا وأسوأها 143 دولارًا). '
        'أما الآن فإن 99.3% من الخسائر تقع بين 10 و25 دولارًا بمتوسط 14.02 دولارًا.', st, lang))
    out += img(CH+'loss_hist.png', 148, st, 'Distribution of losing trades against the $14 cap' if lang=='en' else 'توزيع الصفقات الخاسرة مقابل سقف 14 دولارًا')
    out += img(CH+'mc_dd.png', 152, st, 'Bootstrap simulation: 3,000 random orderings of the same 1,875 trades' if lang=='en' else 'محاكاة إعادة الترتيب: 3,000 ترتيب عشوائي لنفس الصفقات الـ 1,875')
    rows = [
        ('Per-trade volatility' if lang=='en' else 'تقلب الصفقة الواحدة', f'${M["per_trade_sd"]:.2f}'),
        ('Sharpe per trade' if lang=='en' else 'شارب لكل صفقة', f'{M["sharpe_per_trade"]:.3f}'),
        ('t-statistic (1,875 trades)' if lang=='en' else 'إحصائية t (1,875 صفقة)', f'<b>{M["t_stat"]:.2f}</b>'),
        ('Bootstrapped DD median / p95 / p99' if lang=='en' else 'التراجع بالمحاكاة: الوسيط / 95% / 99%', f'${M["mc_dd_median"]:,.0f} / ${M["mc_dd_p95"]:,.0f} / ${M["mc_dd_p99"]:,.0f}'),
        ('Probability of a worse DD than realised' if lang=='en' else 'احتمال تراجع أسوأ من المحقق', f'{M["mc_dd_worse_than_actual"]:.0f}%'),
        ('Bootstrapped monthly P/L: median / p5' if lang=='en' else 'الربح الشهري بالمحاكاة: الوسيط / 5%', f'+${M["monthly_block_median"]:,.0f} / -${abs(M["monthly_block_p5"]):,.0f}'),
        ('Probability of a losing month' if lang=='en' else 'احتمال شهر خاسر', f'{M["monthly_loss_prob"]:.0f}%'),
        ('Trades that escaped the cap' if lang=='en' else 'صفقات تجاوزت السقف', f'{M["losses_over_cap"]}  (-$20.60, -$16.55)'),
    ]
    out.append(data_table(['Risk metric','Value'] if lang=='en' else ['مؤشر المخاطر','القيمة'], rows, st, lang, [86*mm, 78*mm]))
    out.append(Spacer(1, 6))
    out.append(callout(
        'Size the account for a $400 drawdown, not a $200 one' if lang=='en' else 'جهّز الحساب لتراجع 400 دولار لا 200',
        ('The realised $203 drawdown was better than 56% of random orderings of the same trades. In 1 of 20 equally '
         'likely histories you would have seen more than $325, and in 1 of 100 more than $407. On a $200 account a '
         '$325 drawdown is account death - which is why this configuration needs at least $1,500-2,000 of capital, '
         'or 0.01 lots held with a 2x buffer.'
         if lang=='en' else
         'التراجع المحقق (203 دولارات) كان أفضل من 56% من الترتيبات العشوائية لنفس الصفقات. وفي واحدة من كل 20 نسخة '
         'محتملة كنت سترى أكثر من 325 دولارًا، وفي واحدة من كل 100 أكثر من 407 دولارات. على حساب بـ 200 دولار فقط، '
         'تراجع بـ 325 دولارًا يعني نهاية الحساب، ولهذا تحتاج هذه الإعدادات إلى رأس مال لا يقل عن 1,500-2,000 دولار '
         'أو الاحتفاظ بـ 0.01 لوت مع هامش أمان مضاعف.'),
        st, lang, 'bad'))
    out.append(Spacer(1, 5))
    out.append(callout(
        'The stop is not a guarantee' if lang=='en' else 'الإيقاف ليس ضمانًا',
        ('Two trades closed beyond the cap: -$20.60 on an S6 position held 3h58m and -$16.55 on an S1 position held 4 '
         'minutes. The EA closes at market, so a gap or a fast spike fills wherever it fills - up to 47% worse than '
         'planned. If the cap must be exact, place a broker-side stop loss at the price corresponding to $14.'
         if lang=='en' else
         'أُغلقت صفقتان خارج السقف: -20.60 دولارًا لصفقة S6 استمرت 3 ساعات و58 دقيقة، و-16.55 دولارًا لصفقة S1 استمرت '
         '4 دقائق. الإكسبرت يغلق بأمر سوقي، لذا فإن أي فجوة أو قفزة سريعة تُنفّذ عند السعر المتاح، بأسوأ يصل إلى 47% '
         'من المخطط. إذا كان السقف يجب أن يكون دقيقًا، فضع أمر إيقاف خسارة لدى الوسيط عند السعر المقابل لـ 14 دولارًا.'),
        st, lang, 'warn'))
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 7. TIMING ============================
def timing(lang, st):
    setlang(lang)
    out = []
    out += section(8, 'Time analysis' if lang=='en' else 'تحليل التوقيت', st, lang)
    out.append(para(
        'The money stop changed the holding profile completely: average hold fell from 3h17m to 39 minutes '
        '(median 13 minutes), and time in market dropped to an average of 0.16 concurrent positions with a maximum of 5.'
        if lang=='en' else
        'غيّر الإيقاف النقدي سلوك الاحتفاظ بالصفقات جذريًا: انخفض متوسط مدة الصفقة من 3 ساعات و17 دقيقة إلى 39 دقيقة '
        '(الوسيط 13 دقيقة)، وانخفض الوقت الفعلي في السوق إلى متوسط 0.16 صفقة متزامنة وبحد أقصى 5 صفقات.', st, lang))
    out += img(CH+'hours.png', 172, st, 'Net P/L by hour of the day (server time)' if lang=='en' else 'صافي الربح بحسب ساعة اليوم (توقيت السيرفر)')
    out.append(Spacer(1, 2))
    t = Table([[img(CH+'donut.png', 40, st)[0], img(CH+'weekday.png', 74, st)[0], img(CH+'duration.png', 62, st)[0]]],
              colWidths=[46*mm, 74*mm, 52*mm])
    t.setStyle(TableStyle([('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),0),('RIGHTPADDING',(0,0),(-1,-1),0)]))
    out.append(t)
    out.append(Spacer(1, 4))
    hr = sorted(M['hourly'], key=lambda x: x['net'])
    worst = ', '.join(f"{h['hour']:02d}h ${h['net']:+.0f}" for h in hr[:3])
    best = ', '.join(f"{h['hour']:02d}h ${h['net']:+.0f}" for h in reversed(hr[-3:]))
    out.append(para(f'The three weakest hours are {worst}; the three strongest are {best}.'
                    if lang=='en' else
                    f'أضعف ثلاث ساعات هي {worst}، وأقوى ثلاث ساعات هي {best}.', st, lang))
    items_en = [
        'Volatility is now low: with 39-minute holds, overnight swap and news exposure are almost irrelevant.',
        'The 22:00-02:00 block still carries most of the volume - the bridge between the US close and Asia open.',
        'No hour is catastrophic any more: the worst bucket is about -$200 over 11 months, versus -$405 before.',
        'Max 41 trades closed in one day shows bursts; with 0.01 lots that is tolerable, with larger lots it is not.',
    ]
    items_ar = [
        'التقلب أصبح منخفضًا: مع مدة 39 دقيقة للصفقة، لم تبقَ للتبييت أو للأخبار أهمية تُذكر.',
        'فترة 22:00-02:00 ما زالت تحمل أغلب حجم التداول، وهي الجسر بين إغلاق أمريكا وافتتاح آسيا.',
        'لم تعد أي ساعة كارثية: أسوأ ساعة تسجل نحو -200 دولار على 11 شهرًا مقابل -405 دولارات سابقًا.',
        'أقصى عدد صفقات مغلقة في يوم واحد هو 41، وهو مقبول بـ 0.01 لوت وغير مقبول بأحجام أكبر.',
    ]
    out += bullets(items_en if lang=='en' else items_ar, st, lang)
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 8. ROBUSTNESS ============================
def robustness(lang, st):
    setlang(lang)
    out = []
    out += section(9, 'Robustness & stress tests' if lang=='en' else 'المتانة واختبارات الضغط', st, lang)
    out.append(para(
        'Three questions matter for a strategy that depends on a high win rate: how much does it need its best trades, '
        'what cost can it absorb, and what happens if the filter is applied differently?'
        if lang=='en' else
        'ثلاثة أسئلة تهم أي استراتيجية تعتمد على نسبة نجاح مرتفعة: إلى أي مدى تحتاج أفضل صفقاتها؟ وما مقدار التكلفة التي '
        'تتحملها؟ وماذا يحدث إذا طُبّق الفلتر بصورة مختلفة؟', st, lang))
    rows = [
        ('Base run' if lang=='en' else 'التشغيل الأساسي', '1,875', f'+${NET:,.2f}', '-'),
        ('Without best trade' if lang=='en' else 'بدون أفضل صفقة', '1,874', f'+${M["net_wo_top1"]:,.2f}', f'-${M["top1"]:,.2f}'),
        ('Without best 5 trades' if lang=='en' else 'بدون أفضل 5 صفقات', '1,870', f'+${M["net_wo_top5"]:,.2f}', f'-${M["top5"]:,.2f}'),
        ('Without best 10 trades' if lang=='en' else 'بدون أفضل 10 صفقات', '1,865', f'+${M["net_wo_top10"]:,.2f}', f'-${M["top10"]:,.2f}'),
        ('Without S2 + S3 + S9' if lang=='en' else 'بدون S2 و S3 و S9', '1,752', '+$1,867.46', '-$81.37'),
        ('Slippage +25 pts / trade' if lang=='en' else 'انزلاق +25 نقطة لكل صفقة', '1,875', '+$1,901.96', '-$46.96'),
        ('Slippage +50 pts / trade' if lang=='en' else 'انزلاق +50 نقطة لكل صفقة', '1,875', '+$1,855.08', '-$93.84'),
    ]
    out.append(data_table(['Scenario','Trades','Net','Change'] if lang=='en' else ['السيناريو','الصفقات','الصافي','التغيّر'],
                          rows, st, lang, [64*mm, 30*mm, 40*mm, 34*mm]))
    out.append(Spacer(1, 4))
    out += img(CH+'slippage.png', 118, st, None)
    items_en = [
        'The result no longer depends on a few lucky trades: removing the best 5 costs 12.9% of profit, versus 46% before.',
        'The edge survives cost: 50 extra points per trade still leaves +$1,855.',
        'S2 and S3 are now profitable in isolation (+$157 and +$82), so the earlier recommendation to cut them no longer applies.',
        'Everything here is in-sample over one regime (2026). It is evidence, not proof.',
    ]
    items_ar = [
        'لم تعد النتيجة تعتمد على صفقات محظوظة قليلة: حذف أفضل 5 صفقات يكلّف 12.9% من الربح مقابل 46% سابقًا.',
        'الميزة تصمد أمام التكاليف: إضافة 50 نقطة انزلاق لكل صفقة تُبقي +1,855 دولارًا.',
        'الاستراتيجيتان S2 و S3 صارتا مربحتين منفردتين (+157 و+82 دولارًا)، لذا لم تعد التوصية السابقة بحذفهما صالحة.',
        'كل ما سبق داخل نفس العينة ونفس النظام السوقي لعام 2026، فهو دليل وليس برهانًا نهائيًا.',
    ]
    out += bullets(items_en if lang=='en' else items_ar, st, lang)
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 9. COMPARISON ============================
def comparison(lang, st):
    setlang(lang)
    out = []
    out += section(10, 'Run A vs Run B: what the money stop actually did' if lang=='en' else 'مقارنة التشغيلين: ماذا فعل الإيقاف النقدي فعليًا', st, lang)
    out.append(para(
        'Run A = previous configuration (no money stop, S9 active, 15h expiry). Run B = this configuration. '
        'Both cover the same 11 months on the same symbol, so the difference is the settings, not the market.'
        if lang=='en' else
        'التشغيل A = الإعدادات السابقة (بدون إيقاف نقدي، S9 نشطة، صلاحية 15 ساعة). التشغيل B = الإعدادات الحالية. '
        'كلاهما يغطي نفس الأشهر الـ 11 على نفس الزوج، لذا فإن الفرق يعود للإعدادات لا للسوق.', st, lang))
    out += img(CH+'compare.png', 172, st, None)
    def delta(a, b, inv=False):
        d = (b - a) / abs(a) * 100 if a else 0
        good = (d > 0) if not inv else (d < 0)
        col = '#059669' if good else '#dc2626'
        return f"<font color='{col}'>{d:+.0f}%</font>"
    rows = [
        ('Net profit', f'${A["net"]:,.2f}', f'${NET:,.2f}', delta(A['net'], NET)),
        ('Profit factor', f'{A["pf"]:.2f}', f'{PF:.2f}', delta(A['pf'], PF)),
        ('Win rate', f'{A["wr"]:.1f}%', f'{WR:.1f}%', delta(A['wr'], WR, inv=True)),
        ('Average loss', f'${A["avg_l"]:.2f}', f'${AL:.2f}', delta(A['avg_l'], AL, inv=True)),
        ('Worst single loss', f'-${A["worst"]:.2f}', f'-${abs(M["largest_loss"]):.2f}', delta(A['worst'], abs(M['largest_loss']), inv=True)),
        ('Max drawdown $', f'${A["dd"]:,.2f}', f'${DD:,.2f}', delta(A['dd'], DD, inv=True)),
        ('Max drawdown %', f'{A["ddp"]:.1f}%', f'{DDP:.1f}%', delta(A['ddp'], DDP, inv=True)),
        ('Recovery factor', f'{A["rec"]:.2f}', f'{REC:.2f}', delta(A['rec'], REC)),
        ('Breakeven win rate', f'{A["be"]:.1f}%', f'{BE:.1f}%', delta(A['be'], BE, inv=True)),
        ('Average hold', f'{A["hold"]:.2f} h', f'{M["avg_hold_min"]/60:.2f} h', delta(A['hold'], M['avg_hold_min']/60, inv=True)),
        ('Trades', f'{A["n"]:,}', f'{N:,}', delta(A['n'], N)),
    ]
    out.append(data_table(['Metric','Run A','Run B','Change'] if lang=='en' else ['المؤشر','التشغيل A','التشغيل B','التغيّر'],
                          rows, st, lang, [56*mm, 36*mm, 36*mm, 40*mm]))
    out.append(Spacer(1, 6))
    out.append(callout(
        'Reading the trade-off correctly' if lang=='en' else 'القراءة الصحيحة للمقايضة',
        ('Run B earns 5.3% less but carries 64% less drawdown and 86% less tail risk. Risk-adjusted, it is not close: '
         'recovery factor 9.60 vs 3.64 and a breakeven win rate almost 16 points lower. A system that needs 86.7% of '
         'trades to win is one bad month away from disaster; one that needs 71.1% has room to be wrong.'
         if lang=='en' else
         'التشغيل B يربح أقل بنسبة 5.3% لكنه يحمل تراجعًا أقل بنسبة 64% ومخاطرة ذيلية أقل بنسبة 86%. وعلى أساس '
         'المخاطرة المعدّلة لا توجد مقارنة: معامل استرداد 9.60 مقابل 3.64 ونقطة تعادل أقل بنحو 16 نقطة. النظام الذي '
         'يحتاج 86.7% من صفقاته رابحة على حافة الهاوية بعد شهر سيئ واحد، أما الذي يحتاج 71.1% فلديه مساحة للخطأ.'),
        st, lang, 'good'))
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 10. FINDINGS ============================
def findings(lang, st):
    setlang(lang)
    out = []
    out += section(11, 'Detailed findings' if lang=='en' else 'النتائج التفصيلية', st, lang)
    F = [
        ('Tail risk has been structurally removed.',
         'Before, one trade could take 71% of a $200 account; now the largest is 10.3% of the starting balance and 444 losses average $14.02. The loss distribution is a single spike at the cap instead of a long fat tail.',
         'أُزيلت المخاطرة الذيلية هيكليًا.',
         'سابقًا كانت صفقة واحدة قادرة على استهلاك 71% من حساب بـ 200 دولار، أما الآن فأكبر خسارة تمثل 10.3% من رأس المال الافتتاحي، ومتوسط الـ 444 خسارة هو 14.02 دولارًا. توزيع الخسائر أصبح قمة واحدة عند السقف بدلًا من ذيل سميك طويل.'),
        ('The system pays for safety with win rate, not with profit.',
         'Win rate fell 13 points (89.4% -> 76.3%) but net profit fell only 5%. The stop converts about one in eight winners into a controlled loss.',
         'يدفع النظام ثمن الأمان من نسبة النجاح لا من الربح.',
         'انخفضت نسبة النجاح 13 نقطة (من 89.4% إلى 76.3%) بينما انخفض صافي الربح 5% فقط. الإيقاف يحوّل نحو صفقة من كل ثماني صفقات رابحة إلى خسارة محدودة.'),
        ('Safety margin improved for the first time.',
         'Breakeven win rate is now 71.1% against an actual 76.3%: 5.2 points of cushion, versus 2.7 before. Each percentage point of win rate is now worth $370 instead of $758.',
         'تحسّن هامش الأمان لأول مرة.',
         'نقطة التعادل أصبحت 71.1% مقابل 76.3% فعلية، أي هامش 5.2 نقطة بدلًا من 2.7. وكل نقطة مئوية من نسبة النجاح تساوي الآن 370 دولارًا بدلًا من 758.'),
        ('The profit engine is S6 + S7 + S5.',
         'Together they produce $1,442 (74% of net) on 961 trades with PF >= 1.38. S8 adds volume but only $340 on 613 trades.',
         'محرك الربح هو S6 و S7 و S5.',
         'تنتج هذه الثلاث معًا 1,442 دولارًا (74% من الصافي) على 961 صفقة بمعامل ربح لا يقل عن 1.38. أما S8 فتضيف حجمًا لكن 340 دولارًا فقط من 613 صفقة.'),
        ('S2 and S4 are the only value destroyers.',
         'They lose $133 combined with PF 0.81 and 0.92 and produce real drawdown ($159 and $232 at strategy level). Removing them raises net profit and smooths the curve.',
         'الاستراتيجيتان S2 و S4 هما الوحيدتان اللتان تهدران القيمة.',
         'تخسران معًا 133 دولارًا بمعامل ربح 0.81 و0.92 وتنتجان تراجعًا حقيقيًا (159 و232 دولارًا على مستوى الاستراتيجية). حذفهما يرفع صافي الربح ويُنعّم المنحنى.'),
        ('The $14 cap is not always $14.',
         'Two trades closed at -$20.60 and -$16.55 because the EA exits with a market order. Worst case overshoot observed: 47%.',
         'سقف 14 دولارًا ليس دقيقًا دائمًا.',
         'أُغلقت صفقتان عند -20.60 و-16.55 دولارًا لأن الإكسبرت يخرج بأمر سوقي. أسوأ تجاوز ملاحظ: 47%.'),
        ('Entries are over-engineered relative to fills.',
         '83.4% of all orders expire unfilled. The pending-order layer is generating work the market never validates.',
         'منطق الدخول مبالغ فيه مقابل التنفيذ.',
         '83.4% من الأوامر تنتهي دون تنفيذ. طبقة الأوامر المعلقة تولّد عملًا لا يصدّقه السوق أبدًا.'),
        ('The edge is statistically real in-sample.',
         't-statistic 4.05 over 1,875 trades with a per-trade Sharpe of 0.094. A random sequence of the same trades would have produced a worse drawdown 56% of the time.',
         'الميزة حقيقية إحصائيًا داخل العينة.',
         'إحصائية t تساوي 4.05 على 1,875 صفقة، وشارب لكل صفقة 0.094. ولو أُعيد ترتيب نفس الصفقات عشوائيًا لكان 56% من الترتيبات أسوأ تراجعًا.'),
        ('Capital requirements are the binding constraint.',
         'A $203 drawdown on a $200 account is 101%. The 95th percentile of the simulated drawdown ($325) would end such an account. Minimum viable capital: $1,500-2,000 at 0.01 lots.',
         'رأس المال هو القيد الحقيقي.',
         'تراجع بـ 203 دولارات على حساب بـ 200 دولار يعني 101%. والشريحة 95% من التراجع المحاكى (325 دولارًا) كانت ستُنهي مثل هذا الحساب. الحد الأدنى المعقول لرأس المال: 1,500-2,000 دولار بحجم 0.01 لوت.'),
        ('Recent months are stable, not deteriorating.',
         'Sep +$250, Oct -$93, Nov +$69. That is a normal variance band around +$176/month, not a decay signal - but it is also not a fresh high.',
         'الأشهر الأخيرة مستقرة ولا تتدهور.',
         'سبتمبر +250، أكتوبر -93، نوفمبر +69. هذا نطاق تذبذب طبيعي حول متوسط شهري +176 دولارًا وليس إشارة تدهور، لكنه أيضًا ليس قمة جديدة.'),
        ('The system is regime-dependent.',
         'Everything is measured inside one year of gold trending upward with high intraday volatility. A low-volatility or strongly mean-reverting regime would change the win-rate maths.',
         'النظام يعتمد على طبيعة السوق.',
         'كل القياسات داخل سنة واحدة شهدت اتجاهًا صاعدًا في الذهب مع تقلب يومي مرتفع. أما سوق منخفض التقلب أو شديد الارتداد فسيغيّر حسابات نسبة النجاح بالكامل.'),
    ]
    for i, (te, be_, ta, ba) in enumerate(F, 1):
        out.append(Paragraph(f"<b>{i}. {te if lang=='en' else ''}</b>" if lang=='en' else ar(f"{i}. {ta}"),
                             ParagraphStyle('f', parent=st['body'], spaceBefore=5, spaceAfter=2,
                                            textColor=INK)))
        out.append(para(be_ if lang=='en' else ba, st, lang, ParagraphStyle('fb', parent=st['body'], fontSize=st['body'].fontSize-0.2)))
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 11. ACTIONS ============================
def actions(lang, st):
    setlang(lang)
    out = []
    out += section(12, 'Action plan'	if lang=='en' else 'خطة العمل', st, lang)
    rows = [
        ('1', 'Add a broker-side stop at the $14 level (price = entry ± 14 / 1.0 for 0.01 lot)' if lang=='en' else 'إضافة إيقاف خسارة لدى الوسيط عند مستوى 14 دولارًا (السعر = الدخول ± 14 لوت 0.01)',
         'Removes the 47% overshoot risk; the cap becomes exact.' if lang=='en' else 'يلغي خطر التجاوز بنسبة 47% ويجعل السقف دقيقًا.',
         'HIGH' if lang=='en' else 'عالية'),
        ('2', 'Disable S2 and S4 (keep S9 off)' if lang=='en' else 'تعطيل S2 و S4 (وإبقاء S9 معطلة)',
         'Expected +$133 net, 340 fewer trades, lower strategy-level drawdown.' if lang=='en' else 'متوقع +133 دولارًا و340 صفقة أقل وتراجع أقل على مستوى الاستراتيجية.',
         'HIGH' if lang=='en' else 'عالية'),
        ('3', 'Set account capital to $1,500+ before any live use' if lang=='en' else 'رفع رأس المال إلى 1,500 دولار فأكثر قبل أي تشغيل حقيقي',
         'A $325 drawdown (95th percentile) must not be fatal.' if lang=='en' else 'تراجع 325 دولارًا (الشريحة 95%) يجب ألا يكون قاتلًا.',
         'HIGH' if lang=='en' else 'عالية'),
        ('4', 'Re-test on 2024-2025 data' if lang=='en' else 'إعادة الاختبار على بيانات 2024-2025',
         'Confirms the edge outside the 2026 regime.' if lang=='en' else 'يؤكد الميزة خارج نظام 2026 السوقي.',
         'HIGH' if lang=='en' else 'عالية'),
        ('5', 'Cut pending-order churn (entry distance / 2h expiry)' if lang=='en' else 'تقليص إهدار الأوامر المعلقة (مسافة الدخول / صلاحية ساعتين)',
         '83% of orders never fill; fewer, closer orders improve the fill ratio.' if lang=='en' else '83% من الأوامر لا تُنفَّذ، وأوامر أقل وأقرب ترفع نسبة التنفيذ.',
         'MED' if lang=='en' else 'متوسطة'),
        ('6', 'Test a trailing stop after +1R instead of the fixed $14' if lang=='en' else 'اختبار وقف متحرك بعد +1R بدلًا من 14 دولارًا الثابت',
         'May recover part of the lost win rate without restoring the tail.' if lang=='en' else 'قد يستعيد جزءًا من نسبة النجاح المفقودة دون إعادة الذيل.',
         'MED' if lang=='en' else 'متوسطة'),
        ('7', 'Paper-trade 2 months before live capital' if lang=='en' else 'التداول التجريبي شهرين قبل رأس مال حقيقي',
         'Validates execution, spread and slippage at the broker.' if lang=='en' else 'يتحقق من التنفيذ والسبريد والانزلاق عند الوسيط.',
         'MED' if lang=='en' else 'متوسطة'),
    ]
    out.append(data_table(['#','Action','Expected effect','Priority'] if lang=='en' else ['#','الإجراء','الأثر المتوقع','الأولوية'],
                          rows, st, lang, [8*mm, 62*mm, 72*mm, 22*mm]))
    out.append(Spacer(1, 8))
    out.append(callout(
        'Bottom line' if lang=='en' else 'الخلاصة',
        ('With the $14 stop the EA stopped being a lottery ticket and became a system with a measurable, repeatable '
         'edge. It is still a small-account killer if funded with $200, it still depends on one market regime, and it '
         'still wastes three quarters of its orders - but the risk profile now allows you to keep testing it instead '
         'of gambling with it.'
         if lang=='en' else
         'مع الإيقاف النقدي عند 14 دولارًا توقف الإكسبرت عن كونه ورقة يانصيب وأصبح نظامًا له ميزة قابلة للقياس والتكرار. '
         'لكنه ما زال قاتلًا للحسابات الصغيرة إذا مُوّل بـ 200 دولار، وما زال يعتمد على نظام سوقي واحد، وما زال يهدر '
         'ثلاثة أرباع أوامره. لكن ملف المخاطر أصبح يسمح بمواصلة اختباره بدلًا من المقامرة به.'),
        st, lang, 'info'))
    out.append(CondPageBreak(90*mm))
    return out

# ============================ 12. METHOD ============================
def method(lang, st):
    setlang(lang)
    out = []
    out += section(13, 'Methodology, glossary & disclaimer' if lang=='en' else 'المنهجية والمصطلحات وإخلاء المسؤولية', st, lang)
    out.append(callout(
        'Disclaimer' if lang=='en' else 'إخلاء المسؤولية',
        ('This document is an analysis of a backtest, not investment advice. Backtested results are produced with '
         'historical data and known settings; live results differ because of spread, slippage, execution and market '
         'regime. Past performance does not guarantee future results.'
         if lang=='en' else
         'هذه الوثيقة تحليل لنتائج اختبار تاريخي وليست نصيحة استثمارية. النتائج التاريخية تُنتج ببيانات ماضية وإعدادات '
         'معلومة، أما النتائج الحقيقية فتختلف بسبب السبريد والانزلاق والتنفيذ وطبيعة السوق. الأداء السابق لا يضمن '
         'الأداء المستقبلي.'), st, lang, 'warn'))
    out.append(Spacer(1, 8))
    out.append(Spacer(1, 8))
    g = [('Profit factor', 'معامل الربح', 'Gross profit divided by gross loss. Above 1.0 the system makes money.',
           'إجمالي الربح مقسومًا على إجمالي الخسارة، وفوق 1.0 يعني أن النظام مربح.'),
         ('Expectancy', 'التوقع', 'Average net result per trade.',
           'متوسط النتيجة الصافية لكل صفقة.'),
         ('Breakeven win rate', 'نسبة نجاح التعادل', 'The win rate at which the system neither earns nor loses, given its average win and loss.',
           'نسبة النجاح التي يتعادل عندها النظام نظرًا لمتوسط الربح والخسارة.'),
         ('Recovery factor', 'معامل الاسترداد', 'Net profit divided by max drawdown - how much return each dollar of pain buys.',
           'صافي الربح مقسومًا على أقصى تراجع، أي مقدار العائد مقابل كل دولار من الألم.'),
         ('Payoff ratio', 'نسبة العائد إلى الخسارة', 'Average win divided by average loss.',
           'متوسط الربح مقسومًا على متوسط الخسارة.')]
    rows = [(x[0], x[2]) if lang=='en' else (x[1], x[3]) for x in g]
    out.append(data_table(['Term','Meaning'] if lang=='en' else ['المصطلح','المعنى'], rows, st, lang, [40*mm, 124*mm]))
    out += bullets([
        'Data source: the EA\'s own trade ledger exported by the v5.18 HTML report (GoldX9_Backtest_XAUUSDr_trades.csv), 1,875 rows, one row per closed trade.',
        'Every figure is net of commission and swap as recorded by the tester; no slippage was added except in the stress section.',
        'Drawdown is measured on the closed-trade equity curve starting from $200, not on floating equity.',
        'The Monte Carlo section re-orders the actual 1,875 trades at random 3,000 times to show what the drawdown could have been with the same edge and bad luck.',
        'Monthly figures come from the report; the CSV sum differs by $0.09 because of cent-level rounding in the export.',
    ] if lang=='en' else [
        'مصدر البيانات: سجل الصفقات الذي يصدّره الإكسبرت نفسه عبر تقرير HTML نسخة 5.18 (ملف GoldX9_Backtest_XAUUSDr_trades.csv) وعدد صفوفه 1,875 صفًا، صف واحد لكل صفقة مغلقة.',
        'كل الأرقام صافية بعد العمولة والتبييت كما سجّلها المختبر، ولم يُضف أي انزلاق إلا في قسم اختبار الضغط.',
        'يُقاس التراجع على منحنى حقوق الملكية للصفقات المغلقة بدءًا من 200 دولار، وليس على حقوق الملكية العائمة.',
        'قسم مونت كارلو يعيد ترتيب الصفقات الـ 1,875 عشوائيًا 3,000 مرة لبيان حجم التراجع المحتمل بنفس الميزة وسوء الحظ.',
        'الأرقام الشهرية مأخوذة من التقرير، ومجموع ملف CSV يختلف بـ 0.09 دولار بسبب تقريب الكسور في التصدير.',
    ], st, lang)
    return out
if __name__ == '__main__':
    for lg in ('en', 'ar'):
        s, doc, st, tw = build(lg)
        doc.build(s)
        print('built', lg)
