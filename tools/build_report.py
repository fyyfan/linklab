# -*- coding: utf-8 -*-
"""按课程模板生成个人报告 DOCX。运行后需用 Word/LibreOffice 复核分页与字体。"""
import os
from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.enum.section import WD_SECTION
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.enum.text import WD_BREAK

TEMPLATE = r'C:\Users\Lenovo\Downloads\鸿蒙高级应用开发工程师认证_期末大作业个人报告模板.docx'
ROOT = r'D:\Users\Lenovo\Documents\deepseek-harness\default-workspace\LinkLab'
DOCS = os.path.join(ROOT, 'docs')
OUT = r'D:\Users\Lenovo\Documents\deepseek-harness\default-workspace\鸿蒙高级应用开发工程师认证-20230313222-杨帆-期末大作业报告.docx'

NAVY = RGBColor(0x0B, 0x21, 0x36)
INK = RGBColor(0x19, 0x32, 0x47)
MUTED = RGBColor(0x5F, 0x74, 0x86)
CYAN = RGBColor(0x0F, 0xA8, 0x8E)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)


def set_run_font(run, name_cn='宋体', size=12, bold=False, color=None, name_ascii='Times New Roman'):
    run.font.name = name_ascii
    rpr = run._element.get_or_add_rPr()
    rfonts = rpr.find(qn('w:rFonts'))
    if rfonts is None:
        rfonts = OxmlElement('w:rFonts')
        rpr.append(rfonts)
    rfonts.set(qn('w:eastAsia'), name_cn)
    rfonts.set(qn('w:ascii'), name_ascii)
    rfonts.set(qn('w:hAnsi'), name_ascii)
    run.font.size = Pt(size)
    run.bold = bold
    if color is not None:
        run.font.color.rgb = color


def clear_runs(p):
    for r in list(p.runs):
        r._element.getparent().remove(r._element)


def cover_line(p, label, value, underline=True):
    clear_runs(p)
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    p.paragraph_format.left_indent = Cm(2.2)
    p.paragraph_format.line_spacing = 1.2
    p.paragraph_format.space_after = Pt(2)
    r1 = p.add_run(label)
    set_run_font(r1, '宋体', 15, False, INK)
    r2 = p.add_run(value)
    set_run_font(r2, '宋体', 15, False, INK)
    r2.underline = underline


def body(text, first_indent=True, size=12, space_after=0, bold=False):
    p = doc.add_paragraph()
    p.style = doc.styles['Normal']
    p.paragraph_format.line_spacing = 1.5
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.first_line_indent = Pt(size * 2) if first_indent else Pt(0)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    r = p.add_run(text)
    set_run_font(r, '宋体', size, bold, INK)
    return p


def h1(text, page_break=True):
    p = doc.add_paragraph(style='Heading 1')
    p.paragraph_format.page_break_before = page_break
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(8)
    p.paragraph_format.space_after = Pt(14)
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    set_run_font(r, '黑体', 18, True, NAVY)
    return p


def h2(text):
    p = doc.add_paragraph(style='Heading 2')
    p.paragraph_format.space_before = Pt(12)
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    set_run_font(r, '黑体', 14, True, NAVY)
    return p


def caption(text):
    p = doc.add_paragraph(style='图表标题五号')
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(3)
    p.paragraph_format.space_after = Pt(8)
    r = p.add_run(text)
    set_run_font(r, '宋体', 10.5, False, MUTED)
    return p


def picture(path, width_cm, cap):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(6)
    p.paragraph_format.space_after = Pt(0)
    p.add_run().add_picture(path, width=Cm(width_cm))
    caption(cap)


def shade_cell(cell, fill):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), fill)
    tcPr.append(shd)


def set_cell_margins(cell, top=60, bottom=60, left=80, right=80):
    tcPr = cell._tc.get_or_add_tcPr()
    mar = OxmlElement('w:tcMar')
    for tag, val in (('top', top), ('bottom', bottom), ('left', left), ('right', right)):
        el = OxmlElement(f'w:{tag}')
        el.set(qn('w:w'), str(val))
        el.set(qn('w:type'), 'dxa')
        mar.append(el)
    tcPr.append(mar)


def table(headers, rows, widths, font_size=9.5, header_fill='0B2136', align_center=False):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = 'Table Grid'
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = False
    # header
    hdr = t.rows[0]
    trPr = hdr._tr.get_or_add_trPr()
    tblHeader = OxmlElement('w:tblHeader')
    tblHeader.set(qn('w:val'), 'true')
    trPr.append(tblHeader)
    for i, h in enumerate(headers):
        c = hdr.cells[i]
        c.width = Cm(widths[i])
        shade_cell(c, header_fill)
        set_cell_margins(c)
        c.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        p = c.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.line_spacing = 1.0
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(h)
        set_run_font(r, '宋体', font_size, True, WHITE)
    for ridx, row in enumerate(rows):
        cells = t.add_row().cells
        trPrRow = t.rows[-1]._tr.get_or_add_trPr()
        cantSplit = OxmlElement('w:cantSplit')
        trPrRow.append(cantSplit)
        for i, val in enumerate(row):
            c = cells[i]
            c.width = Cm(widths[i])
            set_cell_margins(c)
            c.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
            if ridx % 2 == 1:
                shade_cell(c, 'F2F7FA')
            p = c.paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER if align_center else WD_ALIGN_PARAGRAPH.LEFT
            p.paragraph_format.line_spacing = 1.15
            p.paragraph_format.space_after = Pt(0)
            p.paragraph_format.first_line_indent = Pt(0)
            r = p.add_run(str(val))
            set_run_font(r, '宋体', font_size, False, INK)
    return t


def code(text):
    p = doc.add_paragraph()
    p.paragraph_format.left_indent = Cm(0.4)
    p.paragraph_format.right_indent = Cm(0.2)
    p.paragraph_format.line_spacing = 1.0
    p.paragraph_format.space_before = Pt(4)
    p.paragraph_format.space_after = Pt(6)
    pPr = p._p.get_or_add_pPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), 'F2F5F8')
    pPr.append(shd)
    lines = text.strip('\n').split('\n')
    for i, line in enumerate(lines):
        r = p.add_run(line)
        set_run_font(r, '宋体', 7.8, False, INK, 'Consolas')
        if i != len(lines) - 1:
            r.add_break()
    return p


def bullet(text):
    p = doc.add_paragraph(style='List Bullet')
    p.paragraph_format.line_spacing = 1.4
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.first_line_indent = Pt(0)
    r = p.add_run(text)
    set_run_font(r, '宋体', 11.5, False, INK)


doc = Document(TEMPLATE)

# ---------- cover ----------
cover_line(doc.paragraphs[7], '    课程名称：', '鸿蒙高级应用开发工程师认证')
cover_line(doc.paragraphs[8], '    学    院：', '信息工程学院')
cover_line(doc.paragraphs[9], '    专    业：', '物联网工程（华为班）')
cover_line(doc.paragraphs[10], '    班    级：', '23物联2')
cover_line(doc.paragraphs[11], '    学生姓名：', '杨帆')
cover_line(doc.paragraphs[12], '    学    号：', '20230313222')
cover_line(doc.paragraphs[13], '    指导教师：', '王  旗')
cover_line(doc.paragraphs[14], '    成    绩：', '')
cover_line(doc.paragraphs[15], '    开课时间：', '2026—2027 学年  一  学期')

# ---------- remove old rubric/TOC and body ----------
body_el = doc.element.body
children = list(body_el.iterchildren())
# 保留封面 0..15（15 含 sectPr）；16..28 为评分标准、目录与节分隔；29..85 为旧正文；86 为最终 sectPr
for el in children[16:29]:
    body_el.remove(el)
for el in children[29:86]:
    body_el.remove(el)

# 去掉模板标题样式自带的自动编号，避免“1.1. 1.1”双编号
for style_name in ('Heading 1', 'Heading 2'):
    st = doc.styles[style_name]
    pPr = st.element.get_or_add_pPr()
    for numPr in pPr.findall(qn('w:numPr')):
        pPr.remove(numPr)

# ---------- base styles ----------
normal = doc.styles['Normal']
normal.font.name = 'Times New Roman'
normal.font.size = Pt(12)
normal.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
normal.paragraph_format.line_spacing = 1.5
normal.paragraph_format.space_after = Pt(0)
# 关闭文档网格对行距的吸附，避免 1.5 倍行距被网格放大成近似双倍
normal_pPr = normal.element.get_or_add_pPr()
snap = OxmlElement('w:snapToGrid')
snap.set(qn('w:val'), '0')
normal_pPr.append(snap)
for section in doc.sections:
    grid = section._sectPr.find(qn('w:docGrid'))
    if grid is not None:
        grid.set(qn('w:type'), 'none')

# ---------- 1 项目概述 ----------
h1('1  项目概述', page_break=False)
h2('1.1  基本信息')
caption('表1.1  项目基本信息')
table(
    ['项目要素', '填写内容'],
    [
        ['作品名称', '智舍联动（LinkLab）'],
        ['指定主题', '主题三：联动实验室——智能宿舍自动化规则编排 App'],
        ['姓名（学号）', '杨帆（20230313222）'],
        ['GitHub账号', 'fyyfan'],
        ['GitHub仓库链接', 'https://github.com/fyyfan/linklab'],
        ['小组成员', '无（独立完成）'],
        ['开发环境', 'DevEco Studio 5.0.5；HarmonyOS SDK 5.0.5(17)；ArkTS / ArkUI'],
    ],
    [4.2, 10.0], font_size=10
)
body('说明：GitHub 账号为 fyyfan，仓库地址为 https://github.com/fyyfan/linklab；提交前请确认与学习通作业答案处完全一致。', first_indent=True, size=10, space_after=6)

h2('1.2  项目简介')
body('宿舍是一个典型的“多设备、多环境、多规则”空间：温度高要开空调，湿度高要除湿，光照低要开灯，人离开又要关闭设备。真实使用中，多条规则经常同时命中同一台设备。例如盛夏午后温度 34℃、湿度 71%，“高温制冷”和“闷热通风”都要求控制空调；如果简单按顺序执行，后执行的规则会覆盖先执行的规则，用户既无法解释最终状态，也无法判断哪条规则真正生效。')
body('本项目面向学习智能家居规则编排的学生与宿舍用户，提供一个不需要真实硬件的“联动实验室”：用 Mock 环境模拟传感器，用规则引擎计算设备动作，用日志解释“为什么这样执行”，用 Preferences 持久化保证下次打开还能继续。应用包含主灯、循环扇、空调、加湿器 4 类设备，温度、湿度、光照 3 项可调环境数据，以及 5 条内置规则、3 组演练场景和完整的执行记录。')
body('核心玩法是一个持续闭环：创建或调整规则 → 调整 Mock 环境 → 运行联动 → 观察设备变化与执行顺序 → 发现冲突 → 调整优先级或停用规则 → 再次演练。与环境“只读展示”不同，本应用的规则条件、优先级、启停状态和场景输入都会真实改变后续结果；同一设备被多条规则竞争时，引擎按确定的优先级规则裁决，并把胜者、败者与原因写入日志。')
body('作品的重点不是堆叠页面，而是把“规则编排—条件求值—冲突裁决—设备联动—执行记录—存档恢复”做成一条可复现、可测试的业务链。规则引擎与存档编解码均为纯 ArkTS 逻辑，可以脱离 UI 运行 17 条 Hypium 单元测试；UI 只负责采集输入和展示结果，从而降低页面与业务逻辑的耦合。')

h2('1.3  需求完成情况')
body('对照课程选题要求，核心功能均已完成并在 Previewer 中实际运行；自动化测试 17 条全部通过。完成情况如下表所示。')
caption('表1.2  需求完成情况')
table(
    ['需求', '实现方式', '运行/测试证据', '状态'],
    [
        ['4 类设备', '4 类设备；开关/档位/目标温度', '总览设备卡；Device 模型', '已完成'],
        ['3 项环境', '3 项滑块；场景一键载入', '总览环境舱；3 组场景', '已完成'],
        ['规则增改启停', '规则页；1—4 条件/动作', '规则页截图；validateRule 测试', '已完成'],
        ['双条件规则', '2 条 AND 规则', '默认规则；AND 用例', '已完成'],
        ['冲突处理', '优先级 + 时间 + id；冲突记录', '盛夏午后 2 个冲突；优先级用例', '已完成'],
        ['2 组以上场景', '3 组 Mock 场景', '演练页截图；场景运行', '已完成'],
        ['执行日志', '条件/步骤/冲突；30 条上限', '日志页；ExecutionLog 测试', '已完成'],
        ['持久化恢复', '单 key JSON；解码修复', 'raw=2639、rules=5；编解码测试', '已完成'],
        ['自动化测试', 'Hypium；正常/边界/异常', '17/17 通过；测试输出图', '已完成'],
        ['页面与交互', '四页签；动画/Toast', '3 张实际运行截图', '已完成'],
    ],
    [2.6, 6.2, 4.9, 1.6], font_size=8.2
)
body('未纳入本期范围的内容包括真实硬件、云端同步、账号体系、定时动作与语音控制，均已在 README 的“已知限制”中说明。')

# ---------- 2 系统架构 ----------
h1('2  系统架构')
h2('2.1  整体架构')
body('应用采用四层结构，依赖方向自上而下：表现层只调用状态与用例层，用例层调用领域引擎，数据层只被用例层访问。这样做的直接好处是规则引擎与存档编解码可以脱离 ArkUI 和 Preferences 单独测试，页面改动不会影响冲突裁决逻辑。')
picture(os.path.join(DOCS, 'architecture.png'), 15.0, '图2.1  系统架构图（右侧深色标注为本人负责范围）')
body('表现层由 pages/Index.ets 承担，包含总览、规则、演练、日志四个页签，以及新建/编辑规则的全屏 Sheet。页面通过 @State 保存规则、设备、环境、日志、最近结果和编辑草稿；用户操作只触发 LinkLabStore 的用例方法，不直接改存档。')
body('状态与用例层由 LinkLabStore 统一编排：初始化时读取 Preferences 并解码，规则增删改后写回，运行演练时调用 RuleEngine，随后裁剪日志、发布事件、持久化。RuleEventBus 使用 @ohos.events.emitter 发布 rule-executed 事件，页面可订阅事件摘要，避免执行逻辑反向依赖 UI。')
body('领域引擎层由 RuleEngine 与 StateCodec 组成。RuleEngine 只接收 rules、devices、environment 三个纯数据对象，返回 ExecutionResult；StateCodec 只接收字符串或 PersistedState，返回 DecodeResult。数据层 PreferencesStore 封装 @kit.ArkData 的 Preferences，key 为 linklab_state_v1。')
body('以“拖动温度滑块并运行”为例：Slider.onChange → Index.onMetricChange 更新 temperature → LinkLabStore.setEnvironment 生成新的 EnvironmentState → 点击运行时 LinkLabStore.run 调用 runRules → 引擎按优先级筛选并求值 → 冲突裁决 → 生成 ExecutionStep/ConflictRecord 与设备快照 → Index.syncFromStore 刷新设备卡、结果面板和日志 → persist 将整个 PersistedState 写入 Preferences。图中箭头与这条链路一一对应。')

h2('2.2  模块划分')
caption('表2.1  系统模块及接口关系')
table(
    ['模块', '主要职责', '输入 → 输出', '负责人'],
    [
        ['表现层 Index.ets', '四个页签、规则编辑、滑块/开关、动画与提示', '用户手势 → 用例调用；状态 → 页面', '杨帆'],
        ['用例层 LinkLabStore', '初始化、规则 CRUD、环境设置、演练、日志裁剪、持久化', '页面意图 → 新状态/结果', '杨帆'],
        ['规则引擎 RuleEngine', '条件求值、规则校验、排序、设备占用、冲突裁决', 'rules/devices/env → ExecutionResult', '杨帆'],
        ['存档编解码 StateCodec', 'JSON 编解码、版本检查、损坏修复、环境钳制', 'JSON ↔ PersistedState', '杨帆'],
        ['数据层 PreferencesStore', 'Preferences 初始化、读、写、flush', 'PersistedState JSON ↔ 本地文件', '杨帆'],
        ['事件 RuleEventBus', '发布 rule-executed 事件', 'ExecutionResult → 事件摘要', '杨帆'],
    ],
    [3.5, 6.0, 4.2, 1.6], font_size=9
)
body('模块之间的关键约定是“数据向上、意图向下”：引擎不读取全局变量，也不写 Preferences；Store 不直接操作 UI 组件；UI 不拼接 JSON。一次规则运行结束后，Store 用引擎返回的 devices 快照替换内存设备，避免再通过解析 afterText 文本反推设备状态。这个约定在 4.3 节的问题与修复中有具体说明。')

h2('2.3  本人职责')
body('本项目为独立完成，没有组员。本人承担需求分析、数据建模、规则引擎、持久化、全部页面与交互、17 条自动化测试、架构图/流程图、README、需求说明书和个人报告，并对最终集成结果负责。')
body('关键设计决定有三个。第一，把“条件求值 + 冲突裁决”做成纯函数，输入输出都是普通对象，这样可以在 PC 上直接跑 Hypium，不必依赖模拟器或真实设备。第二，用“设备占用表”而不是“后写覆盖”处理冲突：按优先级排序后，第一个占用某设备的规则获胜，后续同设备动作只记冲突，保证结果确定且可解释。第三，用单 key JSON + 版本号保存整个应用状态，换取实现简单和恢复原子性；同时把编解码独立成 StateCodec，为未来迁移 RDB 留出接口。')
body('对应源码位置：规则引擎在 entry/src/main/ets/engine/RuleEngine.ets，编解码在 engine/StateCodec.ets，用例编排在 store/LinkLabStore.ets，数据适配在 data/PreferencesStore.ets，页面在 pages/Index.ets，测试在 entry/src/test/。Git 提交按模块拆分，具体哈希见 4.3 节。')

# ---------- 3 模块设计 ----------
h1('3  模块设计')
h2('3.1  功能设计')
body('本人负责的核心业务是“规则运行与冲突裁决”。用户从总览页或演练页发起一次运行，应用把当前规则、设备、环境交给引擎；引擎先筛选启用规则并按优先级排序，再逐条判断条件，命中后尝试占用设备；若设备已被更高优先级规则占用，则记录冲突并放弃该动作；所有动作处理完后生成执行结果与日志，页面刷新并写入 Preferences。')
picture(os.path.join(DOCS, 'flow.png'), 10.8, '图3.1  规则执行与冲突裁决业务流程图')
body('流程中有三个关键状态变化。其一是“规则命中状态”：每条启用规则都会生成 RuleEvaluation，matched 为 true/false，条件文本与动作文本一并记录，因此即使用户只看到结果，也能回看“哪条规则为什么命中”。其二是“设备占用状态”：每台设备对应一个 claim，第一个占用者写入 ExecutionStep，后续同设备动作写入 ConflictRecord。其三是“存档状态”：运行结束后 devices 用引擎返回的快照替换，日志插入到列表头部并裁剪到 30 条，随后整体写入 Preferences。')
body('边界情况在设计中提前处理：没有启用规则时返回空结果并提示“当前没有启用规则”；环境未命中任何规则时提示“设备保持原状”；目标设备不存在时跳过动作并记录“目标设备不在线”；同一设备被多条规则控制时按 priority 降序、createdAt 升序、id 字典序裁决；规则数组为空时启动阶段补种子规则，避免出现无法操作的空白页。')
body('“闷热通风”是双条件规则的典型例子：温度 ≥26℃ 且 湿度 ≥65% 才命中，动作是空调 25℃ + 循环扇 80%。在盛夏午后（34℃/71%/850lx）下，它与“高温制冷”同时命中空调，P100 的闷热通风获胜，高温制冷的空调 23℃ 被覆盖，日志记录 2 个冲突；循环扇动作不受影响，最终显示 2 台设备运行。')

h2('3.2  数据设计')
body('领域对象均为纯数据类，字段使用 string/number/boolean/枚举与数组，不包含 UI 状态或系统句柄。这样既方便 JSON 序列化，也方便在测试中直接构造。')
caption('表3.1  主要数据模型')
table(
    ['类/数据对象', '关键字段与类型', '业务含义', '存储与读取'],
    [
        ['AutomationRule', 'id:string, name:string, enabled:boolean, priority:number, matchMode:MatchMode, conditions:RuleCondition[], actions:RuleAction[], createdAt/updatedAt:number', '一条自动化规则；priority 决定冲突胜负', 'JSON 数组 rules[]'],
        ['RuleCondition', 'metric:Metric, op:CompareOp, value:number', '一个环境条件，如“温度 ≥ 26℃”', '嵌套在 rule.conditions'],
        ['RuleAction', 'deviceType:DeviceType, power:boolean, level:number, target:number', '一个设备动作；level 用于灯/扇，target 用于空调', '嵌套在 rule.actions'],
        ['Device', 'id, type, name, room, isOn, level, target, updatedAt', '设备当前状态；引擎在副本上修改', 'devices[]'],
        ['EnvironmentState', 'temperature, humidity, illuminance:number', 'Mock 环境读数', 'environment 对象'],
        ['Scenario', 'id, name, subtitle, temperature, humidity, illuminance, accent', '场景预设与卡片配色', 'scenarios[]'],
        ['ExecutionResult', 'ranAt, scenarioName, environment, evaluations[], steps[], conflicts[], summary, devices[]', '一次运行的完整结果与设备快照', '运行时内存；日志抽取字段'],
        ['ExecutionLog', 'id, ranAt, scenarioName, environment, evaluations[], steps[], conflicts[], summary', '可持久化的执行记录', 'logs[]，最多 30 条'],
        ['PersistedState', 'schemaVersion, rules[], devices[], environment, scenarios[], logs[], lastScenario', '存档根对象', 'Preferences 单 key JSON'],
    ],
    [3.1, 5.6, 3.6, 1.9], font_size=8.6
)
body('存储采用 HarmonyOS Preferences，文件名为 linklab_preferences，key 为 linklab_state_v1，value 是完整 JSON。选择 Preferences 而不是 RDB 的原因是：本应用的核心状态是一份“单文档”配置（规则、设备、环境、场景、日志），没有复杂联表查询；单 key 写入可以保证一次 flush 恢复整体状态，代码量和测试成本更低。日志最多 30 条，数据量很小，不需要分页查询。')
body('版本字段 schemaVersion 用于未来迁移。decodeState 会检查版本、数组结构与字段类型；非法 JSON、版本不匹配、规则/设备/场景损坏时回退默认值，并通过 DecodeResult.message 给出可展示的修复说明。环境值越界时按温度 10—40℃、湿度 0—100%、光照 0—1200lx 钳制。')

h2('3.3  接口设计')
body('接口按“引擎—编解码—用例—数据”四组划分。引擎接口不抛业务异常，非法输入用 false 或中文错误串表达；用例层负责把错误转成 Toast；数据层把系统异常向上抛，由 UI 提示“保存失败”。')
caption('表3.2  模块接口')
table(
    ['接口/方法', '输入参数', '返回值', '异常/边界处理'],
    [
        ['evaluateCondition(condition, env)', 'RuleCondition, EnvironmentState', 'boolean', '非法 metric/op、NaN 返回 false'],
        ['evaluateRule(rule, env)', 'AutomationRule, EnvironmentState', 'boolean', '空条件返回 false；ALL/ANY 分支'],
        ['validateRule(rule)', 'AutomationRule', 'string（空串=合法）', '名称、优先级、条件数、动作数、重复设备、阈值范围'],
        ['sortRules(rules)', 'AutomationRule[]', '排序后的新数组', '不改原数组；三级稳定排序'],
        ['runRules(rules, devices, env, name, now)', '规则、设备、环境、场景名、时间', 'ExecutionResult', '设备缺失记冲突；输入设备不被修改'],
        ['encodeState(state)', 'PersistedState', 'string', '—'],
        ['decodeState(raw)', 'string', 'DecodeResult', '空/损坏/版本/字段异常均回退默认'],
        ['LinkLabStore.init/run/persist', 'Context / 场景名 / —', 'Promise<void> / ExecutionResult / Promise<void>', '初始化失败 resetDemo；保存失败由 UI 捕获'],
        ['PreferencesStore.read/write', '— / JSON 字符串', 'Promise<string> / Promise<void>', '未初始化写入抛错；UI 显示失败提示'],
    ],
    [4.2, 4.0, 3.3, 2.7], font_size=8.6
)
body('调用关系上，页面只依赖 LinkLabStore；Store 依赖 RuleEngine、StateCodec、PreferencesStore 和 EventBus；RuleEngine 只依赖 Models；StateCodec 依赖 Models、Defaults 与 RuleEngine.validateRule。这样的依赖图没有环，替换存储或替换页面都不会影响引擎。输入不符合预期时，校验接口返回中文错误串，UI 直接显示在编辑 Sheet 底部；运行时的设备缺失、规则为空等则进入日志，不阻断其他动作。')

# ---------- 4 代码实现与贡献 ----------
h1('4  代码实现与贡献')
body('本章选取四个最能代表本人工作的实现：冲突裁决主循环、规则校验、存档解码与用例层持久化、页面运行编排。代码均来自本仓库实际文件，提交哈希见表4.1。')

h2('4.1  核心代码')
h3_text = '（1）冲突裁决主循环：RuleEngine.runRules'
p = doc.add_paragraph()
p.paragraph_format.space_before = Pt(6)
r = p.add_run(h3_text); set_run_font(r, '黑体', 11.5, True, NAVY)
body('这段代码解决的问题是：多条规则同时命中同一设备时，不能让“后执行”隐式覆盖“先执行”，而要给出可解释的胜者与败者。实现上先把输入设备克隆到 workingDevices，保证测试可以断言“入参不被修改”；再过滤启用规则并按优先级排序；随后用 claims 记录每台设备被哪条规则占用。第一个占用者执行动作并生成 ExecutionStep，后续同设备动作只生成 ConflictRecord，不进入 steps。')
code(r'''
const orderedRules = sortRules(enabledRules);
const claims = new Map<string, ExecutionStep>();
const claimOwners = new Map<string, AutomationRule>();

for (let i = 0; i < matchedRules.length; i++) {
  const rule = matchedRules[i];
  for (let j = 0; j < rule.actions.length; j++) {
    const action = rule.actions[j];
    const target = findDevice(workingDevices, action.deviceType);
    if (target === undefined) {
      conflicts.push(new ConflictRecord(action.deviceType,
        deviceTypeLabel(action.deviceType), '', '', 0,
        rule.id, rule.name, rule.priority, '目标设备不在线，动作被跳过'));
      continue;
    }
    const key = action.deviceType;
    const owner = claims.get(key);
    if (owner !== undefined) {
      const winner = claimOwners.get(key);
      const winnerRule = winner === undefined ? rule : winner;
      conflicts.push(new ConflictRecord(action.deviceType, target.name,
        winnerRule.id, winnerRule.name, winnerRule.priority,
        rule.id, rule.name, rule.priority,
        conflictReason(winnerRule, rule)));
      continue;
    }
    const beforeText = deviceStateText(target);
    target.isOn = action.power;
    if (action.power && action.deviceType === DeviceType.AC
        && action.target > 0) {
      target.target = action.target;
    }
    target.updatedAt = now;
    steps.push(new ExecutionStep(steps.length + 1, rule.id,
      rule.name, rule.priority, action.deviceType, target.name,
      actionText(action), beforeText, deviceStateText(target)));
    claims.set(key, steps[steps.length - 1]);
    claimOwners.set(key, rule);
  }
}
''')
body('排序规则由 sortRules 实现：priority 降序；相同优先级时 createdAt 升序；仍相同则按 id 字典序。这样即使两条规则优先级与创建时间完全一样，执行顺序也稳定可复现，不会因数组遍历顺序变化而改变结果。冲突原因由 conflictReason 生成，分为“优先级更高”“创建时间更早”“编号稳定排序”三种，直接展示在日志里。')

h2_text = '（2）规则校验：validateRule'
p = doc.add_paragraph()
p.paragraph_format.space_before = Pt(6)
r = p.add_run(h2_text); set_run_font(r, '黑体', 11.5, True, NAVY)
body('规则来自用户输入，必须在进入引擎前拦截非法数据。validateRule 返回空串表示合法，否则返回可直接展示的中文错误。校验覆盖名称长度、优先级 1—100、条件 1—4 个、动作 1—4 个、指标/比较符合法性、阈值范围、空调 16—30℃、灯/扇 0—100%、同一设备只能有一个动作。这样 UI 不需要重复写校验逻辑，引擎也不会因为脏数据抛异常。')
code(r'''
export function validateRule(rule: AutomationRule): string {
  const name = rule.name.trim();
  if (name.length === 0) { return '规则名称不能为空'; }
  if (!Number.isInteger(rule.priority)
      || rule.priority < 1 || rule.priority > 100) {
    return '优先级必须是 1—100 的整数';
  }
  if (rule.conditions.length < 1) { return '至少需要 1 个触发条件'; }
  if (rule.conditions.length > 4) { return '最多支持 4 个触发条件'; }
  for (let i = 0; i < rule.conditions.length; i++) {
    const condition = rule.conditions[i];
    if (!isValidMetric(condition.metric)) {
      return `第 ${i + 1} 个条件的监测项不合法`;
    }
    if (!Number.isFinite(condition.value)) {
      return `第 ${i + 1} 个条件的阈值必须是数字`;
    }
    if (condition.value < metricMin(condition.metric)
        || condition.value > metricMax(condition.metric)) {
      return `第 ${i + 1} 个条件的阈值超出合理范围`;
    }
  }
  const usedTypes: string[] = [];
  for (let i = 0; i < rule.actions.length; i++) {
    const action = rule.actions[i];
    if (usedTypes.indexOf(action.deviceType) >= 0) {
      return '同一设备只能配置一个动作';
    }
    usedTypes.push(action.deviceType);
    if (action.power && action.deviceType === DeviceType.AC
        && (action.target < 16 || action.target > 30)) {
      return '空调目标温度必须在 16—30℃ 之间';
    }
  }
  return '';
}
''')

h2_text = '（3）存档解码与用例层持久化'
p = doc.add_paragraph()
p.paragraph_format.space_before = Pt(6)
r = p.add_run(h2_text); set_run_font(r, '黑体', 11.5, True, NAVY)
body('存档是应用可靠性的关键。decodeState 先判断空串，再尝试 JSON.parse；版本不等于 1 时直接回退默认；规则、设备、场景任一结构损坏时，用默认值修复并返回 recovered=true 与可读提示；最后对环境值做钳制。LinkLabStore.init 负责调用它并把结果应用到内存，persist 则把整个 PersistedState 编码后一次写入并 flush。')
code(r'''
export function decodeState(raw: string): DecodeResult {
  if (raw === undefined || raw === null || raw.trim().length === 0) {
    return new DecodeResult(defaultStateWithFreshIds(), false, '');
  }
  try {
    const parsed = JSON.parse(raw) as PersistedState;
    if (parsed === null || parsed === undefined
        || parsed.schemaVersion !== SCHEMA_VERSION) {
      return new DecodeResult(defaultStateWithFreshIds(),
        true, '存档版本不兼容，已载入演示数据');
    }
    const rules = parseRules(parsed.rules);
    const devices = parseDevices(parsed.devices);
    const scenarios = parseScenarios(parsed.scenarios);
    ...
    const finalRules = rules === null ? defaultRules() : rules;
    const finalDevices = devices === null ? defaultDevices() : devices;
    const finalScenarios = scenarios === null ? defaultScenarios() : scenarios;
    return new DecodeResult(
      new PersistedState(SCHEMA_VERSION, finalRules, finalDevices,
        parseEnvironment(parsed.environment), finalScenarios,
        parseLogs(parsed.logs), parsed.lastScenario),
      recovered,
      recovered ? `部分${messages.join('、')}，已使用默认值修复` : '');
  } catch (error) {
    return new DecodeResult(defaultStateWithFreshIds(), true,
      '本地存档无法解析，已恢复默认数据');
  }
}

async persist(): Promise<void> {
  await this.prefs.write(encodeState(this.toState()));
  this.lastSavedAt = Date.now();
}
''')

h2_text = '（4）页面运行编排'
p = doc.add_paragraph()
p.paragraph_format.space_before = Pt(6)
r = p.add_run(h2_text); set_run_font(r, '黑体', 11.5, True, NAVY)
body('页面不直接计算规则，只把用户意图交给 Store。拖动滑块时先更新本地 @State，让数值实时跟手；松手（SliderChangeMode.End）才写存档，避免拖动过程中频繁 flush。点击运行时调用 store.run，立即 syncFromStore 刷新设备、结果和日志，再异步 persist；Toast 显示摘要，用户不需要自己判断成功与否。')
code(r'''
private onMetricChange(metric: Metric, value: number,
    mode: SliderChangeMode): void {
  if (metric === Metric.TEMPERATURE) {
    this.temperature = Math.round(value * 2) / 2;
  } else if (metric === Metric.HUMIDITY) {
    this.humidity = Math.round(value);
  } else {
    this.illuminance = Math.round(value);
  }
  this.store.setEnvironment(this.temperature,
    this.humidity, this.illuminance);
  if (mode === SliderChangeMode.End) { this.persistNow(); }
}

private runNow(scenarioName: string, goToResult: boolean): void {
  if (!this.ready) { return; }
  const result = this.store.run(scenarioName);
  this.syncFromStore();
  this.persistNow();
  if (goToResult) { this.activeTab = 2; }
  this.showToast(result.summary);
}
''')

h2('4.2  技术应用')
body('ArkTS 方面，使用 enum 表达设备类型、指标、比较符与匹配方式，避免字符串魔法值；使用 class 构造函数保证每个字段都有初始值；使用 Map 记录设备占用；使用模板字符串生成冲突原因与执行摘要。规则引擎、校验、编解码都写成 export function，不依赖 this，便于测试和复用。严格类型让“设备类型拼错”“条件阈值传字符串”在编译期暴露，而不是运行时才崩溃。')
body('ArkUI 方面，页面用 @State 管理规则、设备、环境、日志、最近结果和编辑草稿；用 @Builder 拆分 Header、设备卡、规则卡、场景卡、结果面板、编辑 Sheet 和确认框；用 ForEach 渲染列表；用 Slider/Toggle/TextInput 完成输入；用 animation 和 animateTo 做页签与设备状态过渡；用 Scroll + Flex 换行适配手机宽度。规则编辑采用全屏 Sheet，而不是新开页面，减少页面间传参和状态同步成本。')
body('持久化方面，选择 @kit.ArkData 的 Preferences，而不是 RDB。原因是本应用的核心状态是一份单文档配置，规则与日志没有复杂联表查询；单 key JSON + flush 可以一次恢复整体状态，代码路径短、测试容易。局限是每次保存都要重写整个 JSON，日志很大时性能会下降，也不支持并发事务；因此日志上限设为 30 条，并把编解码独立成 StateCodec，为未来迁移 RDB 留接口。')
body('事件通信方面，使用 @ohos.events.emitter 发布 rule-executed 事件，携带 summary、stepCount、conflictCount、ranAt。页面订阅后显示事件摘要，Store 不需要持有页面引用。开发工具方面，使用 DevEco Studio 5.0.5 与 API 17 编译，使用 hvigorw 的 test 任务在 PC Previewer 中真实执行 Hypium 用例；构建与测试命令均写入 README，便于复现。')

h2('4.3  Git提交记录')
body('仓库按“一个提交一个主题”拆分，以下为本人实际提交（本地 main 分支；远程仓库推送后哈希不变）。提交说明使用 type(scope): summary，能直接从历史看出模块边界。')
caption('表4.1  本人Git提交记录')
table(
    ['Commit短哈希', '提交说明', '涉及文件/功能'],
    [
        ['89afced', 'chore: 初始化 HarmonyOS 工程与应用资源', 'AppScope、build-profile、module.json5、图标与字符串'],
        ['8351fc5', 'feat(model): 建立规则/设备/场景领域模型', 'model/Models.ets、Defaults.ets'],
        ['96a946b', 'feat(engine): 实现条件求值、校验与冲突裁决', 'engine/RuleEngine.ets'],
        ['946b058', 'feat(data): 实现 Preferences 存档与损坏恢复', 'engine/StateCodec.ets、data/PreferencesStore.ets'],
        ['557d1b0', 'feat(store): 编排规则用例与执行日志', 'store/LinkLabStore.ets、common/EventBus.ets'],
        ['b81b2b4', 'feat(ui): 完成总览/规则/演练/日志交互', 'pages/Index.ets（1989 行）'],
        ['57f6ae2', 'test: 增加 17 条 Hypium 规则与存档测试', 'entry/src/test/*.test.ets'],
        ['c46f172', 'docs: 补充需求说明书、README、架构图与运行截图', 'README、docs、tools'],
    ],
    [2.2, 6.2, 5.8], font_size=9
)
body('说明：上述哈希为本地仓库实际提交；报告生成后如需补充“报告/录屏”文件，会再增加一个 docs 提交，不影响代码提交。GitHub 推送步骤与账号配置见 docs/GITHUB_SETUP.md。')

# ---------- 5 模块测试 ----------
h1('5  模块测试')
h2('5.1  Mock测试设计')
body('本项目的测试对象是规则引擎与存档编解码，不依赖 UI、Preferences 或真实设备，因此不需要替换系统服务的复杂 Mock。测试直接构造 AutomationRule、Device、EnvironmentState 与 JSON 字符串，断言 evaluateRule、runRules、validateRule、encodeState/decodeState 的返回值。这样做的原因是：这三块是业务正确性的核心，且都是纯函数；页面交互则通过 Previewer 实际运行与截图验证。')
body('17 条用例分为三类：正常 5 条（双条件命中、优先级冲突、运行不修改入参、规则编解码、日志编解码）；边界 7 条（只满足一个条件、阈值等号、同优先级、无启用规则、空存档、环境越界、空规则数组）；异常 5 条（非法规则、设备离线、损坏 JSON、版本不匹配、规则结构损坏）。每条用例都有明确的预期值，失败时 Hypium 会输出断言差异。')
caption('表5.1  代表性测试用例')
table(
    ['类别', 'Mock输入/前置条件', '预期结果', '实际'],
    [
        ['正常', '30℃/70%，AND规则（≥26且≥65）', 'evaluateRule 返回 true', '通过'],
        ['边界', '26℃/65%，阈值取等号', '返回 true', '通过'],
        ['正常', 'P100 与 P80 同时控制空调', 'P100 获胜，1 条 ConflictRecord', '通过'],
        ['边界', '同优先级，createdAt 100/200', 'createdAt 较早者获胜', '通过'],
        ['边界', '唯一规则 enabled=false', 'steps=0，提示无启用规则', '通过'],
        ['异常', '删除空调设备后运行制冷规则', 'steps=0，1 条“设备不在线”冲突', '通过'],
        ['异常', 'raw="{not a valid json"', '回退 5 条默认规则，recovered=true', '通过'],
        ['正常', '5 条规则含中文名，编码后再解码', '规则数、名称、条件数一致', '通过'],
    ],
    [1.5, 6.4, 4.6, 1.7], font_size=8.5
)

h2('5.2  测试结果')
body('在工程根目录执行 hvigorw test 后，Hypium 在 PC Previewer 中真实运行 17 条用例，结果为 17 通过、0 失败、0 错误、0 忽略。下表与图5.1来自实际 test_result.txt，不是只编译测试文件。')
caption('表5.2  测试汇总')
table(
    ['测试套件', '用例数', '通过', '失败/错误', '覆盖重点'],
    [
        ['RuleEngine', '9', '9', '0', '条件求值、排序、冲突、设备离线、入参不可变'],
        ['StateCodec', '8', '8', '0', '规则/日志往返、空存档、损坏、版本、越界、空数组'],
        ['合计', '17', '17', '0', '正常 5、边界 7、异常 5'],
    ],
    [3.2, 2.2, 2.0, 2.4, 4.4], font_size=9.2
)
picture(os.path.join(DOCS, 'test-output.png'), 15.0, '图5.1  hvigorw test 实际输出（2026-12-07 22:34）')
body('原始输出保存在 docs/evidence/test-result.txt。测试覆盖了评分要求的三类情况：正常路径验证主流程；边界路径验证等号、空集合、同优先级；异常路径验证非法输入、设备缺失、JSON 损坏。规则引擎 9 条、编解码 8 条，均超过“每位成员至少 3 条”的要求。')

h2('5.3  问题与修复')
body('开发中遇到一个真实且影响较大的问题：最初 ExecutionResult 没有携带设备快照，Store 为了更新页面设备状态，只能在 run 之后解析 ExecutionStep.afterText，用正则提取“亮度 80%”“制冷 25℃”中的数字。这个方案在“已关闭”时无法判断开关，在文案调整后还会静默失效；更严重的是，它把展示文本当成了业务数据，破坏了“引擎输出即事实”的边界。')
body('定位过程：先写了一个断言“运行后 Store.devices 中空调应为开启、25℃”，发现偶发失败；打印 afterText 后确认正则只能拿到数字，拿不到 isOn；进一步检查发现 Engine 内部其实已经在 workingDevices 上完成了修改，只是没有把快照返回。修复方式是给 ExecutionResult 增加 devices: Device[] 字段，runRules 返回 workingDevices，Store 直接 this.devices = result.devices，删除文本解析。随后补充 normal_runDoesNotMutateInputDeviceObjects 与冲突用例，保证输入不被修改且输出快照正确。')
body('第二个问题是空规则数组的恢复。某次 Previewer 重启后规则页显示 0 条，排查发现存档里 rules=[] 被 decodeState 当成合法空数组，UI 没有可操作规则。修复方式是在 parseRules 中把空数组视为 null，由 decodeState 回退 5 条种子规则，并返回“规则列表为空”的修复提示；同时新增 boundary_emptyRuleArrayRebuildsSeedRules 用例。该修复对应的提交在 feat(data) 与 test 两个提交中，报告表4.1可查。')
body('这两个问题的共同教训是：不要让 UI 文本承担业务状态，也不要把“空”简单当成“合法”。修复后，设备状态由强类型对象传递，空规则有明确兜底，测试数量从 15 条增加到 17 条，回归全部通过。')

# ---------- 6 运行与总结 ----------
h1('6  运行与总结')
h2('6.1  运行效果')
body('应用在 HarmonyOS Previewer（API 17，540×1170）中实际渲染并运行。图6.1从左到右依次是总览、规则、演练三个页面：总览页显示 5 条启用规则、4 台设备、3 项环境读数；规则页显示 P100/P80/P70 等规则及 AND 标识；演练页载入“盛夏午后”后显示“命中 2 条规则，执行 2 个设备动作，2 个冲突动作被覆盖”。')
picture(os.path.join(DOCS, 'screens.png'), 15.2, '图6.1  应用运行效果（总览 / 规则 / 演练）')
body('一次完整操作如下：启动后看到 5 条规则和 4 台待机设备；把温度拖到 34℃、湿度 71%、光照 850lx，点击“运行一次联动”；引擎先命中 P100 闷热通风（空调 25℃、风扇 80%），再命中 P80 高温制冷（空调 23℃、风扇 60%），空调被 P100 占用，P80 的空调动作被覆盖，最终 2 台设备运行、2 个冲突写入日志；切到规则页可以看到 5 条规则和各自的优先级；切到演练页可以看到场景卡、执行摘要和冲突提示。')
body('界面上所有关键结果都有反馈：设备卡从 STANDBY 变为 ON 并显示档位/目标温度；运行按钮点击后 Toast 显示摘要；最近一次联动卡显示执行步骤；规则启停后开关立即变色；保存成功/失败会更新右上角“已保存/保存失败”；删除规则和清空日志都有二次确认。规则编辑 Sheet 中，条件与动作数量、优先级、匹配方式、错误提示都在同一屏内完成，不需要来回跳页。')

h2('6.2  数据恢复与集成')
body('持久化链路如图6.2：每次规则增删改、设备开关/调节、环境滑块松手、场景演练后，Store 把当前 rules/devices/environment/scenarios/logs 组装成 PersistedState，经 encodeState 变成 JSON，写入 Preferences 的 linklab_state_v1 并 flush；应用启动时读取同一 key，经 decodeState 校验/修复后 applyState，再由 syncFromStore 刷新页面。')
picture(os.path.join(DOCS, 'persistence.png'), 15.2, '图6.2  数据保存与进程重启恢复')
body('实际启动日志给出了恢复证据：')
code(r'''
[LINKLAB] loaded rules=5 devices=4 raw=2639 recovered=false
[LINKLAB] sync rules=5 devices=4
''')
body('raw=2639 说明启动时读到了非空的完整存档（不是首次启动的空串），rules=5、devices=4 说明规则与设备集合已恢复，recovered=false 说明结构与版本校验通过。规则、设备、环境、场景、日志都在同一个 PersistedState 中，编解码测试 normal_roundTripKeepsRulesAndChineseText 与 normal_roundTripKeepsExecutionLog 分别验证了规则与日志的往返一致性；环境越界、损坏 JSON、版本不匹配、空规则数组则由另外 5 条异常/边界用例覆盖。')
body('集成方面，页面与 Store、Store 与 Engine、Store 与 Preferences 的接口在 3.3 节固定；运行结果通过 ExecutionResult 一次返回，页面不再自行拼接业务数据。事件总线只传递摘要，不承担状态同步，避免出现“页面和 Store 各存一份状态”的不一致。')

h2('6.3  个人总结')
body('这次开发让我对“状态管理”和“持久化”的边界有了更具体的认识。最初我把“页面显示的设备状态”和“引擎计算后的设备状态”混在一起，导致必须从 afterText 反推设备；后来把 ExecutionResult 设计成包含 devices 快照的完整结果，页面只做展示，问题才真正消失。这个过程让我意识到：ArkUI 的 @State 适合管理页面状态，但业务事实应该由强类型对象承载；持久化也不只是“存一个 JSON”，还要考虑版本、损坏、空值和恢复提示。')
body('我围绕一个具体疑问查阅了资料：规则与日志数据量不大，应该用 Preferences 还是 RDB？我首先阅读了华为开发者联盟的《数据持久化：Preferences》与《关系型数据库》概览，确认 Preferences 适合 Key-Value 小数据、单进程、整份读写；RDB 适合结构化、查询、事务与较大数据。随后对照 API 17 的接口签名，确认 getPreferences/put/flush 的异步用法；又看了 OpenHarmony ide_previewer 的 VirtualScreenImpl 源码，理解 Previewer 的图像通道，才把运行截图从 WebSocket 帧中解析出来。最后用实际编译、17 条测试和重启日志交叉验证，而不是只相信博客结论。')
body('基于这些资料，我选择 Preferences：本应用是单文档状态，日志上限 30 条，没有联表查询；单 key 写入可以保证一次 flush 恢复整体，代码与测试成本最低。它的局限也很明确：每次保存重写整个 JSON，数据量大时性能下降；没有事务与并发控制；不适合复杂查询。如果未来日志增长到数千条，或需要按规则/设备检索，就应该迁移到 RDB，用规则表、条件表、动作表、日志表与执行步骤表拆开。')
body('下一步我计划用 4 周做一次具体升级：第 1 周把 PersistedState 迁移为 RDB，设计 rules/conditions/actions/logs/steps 五张表与版本迁移；第 2 周用 @ObservedV2/@Trace 重构页面状态，比较 V1 与 V2 的刷新差异；第 3 周把规则引擎扩展到延时、定时、设备离线重试，并补充属性测试；第 4 周在真机上验证进程杀死、低内存、权限变化下的恢复。验证办法是：每个阶段先写失败测试，再实现，最后用 DevEco 真机与 Previewer 双端跑同一组用例，并对照官方 API 文档与 Release Notes 确认版本行为。')
body('资料路径方面，我优先使用华为开发者联盟的 HarmonyOS Guides/API Reference、DevEco Studio 版本说明、OpenHarmony 源码仓库；对博客和二手文章只用来定位关键词，结论必须回到官方文档或源码核对。具体链接见参考文献。通过这次作业，我不仅完成了功能，更形成了“先定义数据与接口，再写页面；先写可执行测试，再谈完成”的开发习惯，这会继续影响我后续的鸿蒙学习。')

h2('参考文献')
refs = [
    '[1] 华为开发者联盟. 数据持久化：Preferences[EB/OL]. https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/data-persistence-by-preferences，2026-12-07.',
    '[2] 华为开发者联盟. ArkTS 状态管理概述[EB/OL]. https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-state-management-overview，2026-12-07.',
    '[3] 华为开发者联盟. 使用 emitter 进行线程间通信[EB/OL]. https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-common-events-emitter，2026-12-07.',
    '[4] 华为开发者联盟. 单元测试[EB/OL]. https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/unit-test，2026-12-07.',
    '[5] OpenHarmony. ide_previewer / mock/rich/VirtualScreenImpl.cpp[EB/OL]. https://gitcode.com/openharmony/ide_previewer，2026-12-07.',
]
for ref in refs:
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    p.paragraph_format.line_spacing = 1.3
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.first_line_indent = Pt(0)
    r = p.add_run(ref)
    set_run_font(r, '宋体', 9.5, False, INK)

# ---------- header/footer ----------
sec = doc.sections[-1]
sec.header.is_linked_to_previous = False
hp = sec.header.paragraphs[0]
hp.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = hp.add_run('鸿蒙高级应用开发工程师认证 · 期末大作业报告 · 智舍联动')
set_run_font(r, '宋体', 8.5, False, MUTED)

sec.footer.is_linked_to_previous = False
fp = sec.footer.paragraphs[0]
for child in list(fp._p):
    if child.tag != qn('w:pPr'):
        fp._p.remove(child)
fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
r1 = fp.add_run('第 '); set_run_font(r1, '宋体', 9, False, MUTED)
fld1 = OxmlElement('w:fldSimple')
fld1.set(qn('w:instr'), 'PAGE')
run_el = OxmlElement('w:r')
t = OxmlElement('w:t'); t.text = '1'
run_el.append(t)
fld1.append(run_el)
fp._p.append(fld1)
r2 = fp.add_run(' 页'); set_run_font(r2, '宋体', 9, False, MUTED)

# page numbering starts at 1 for report section
for pn in sec._sectPr.findall(qn('w:pgNumType')):
    sec._sectPr.remove(pn)
pgNumType = OxmlElement('w:pgNumType')
pgNumType.set(qn('w:start'), '1')
sec._sectPr.append(pgNumType)

# update fields on open
settings = doc.settings.element
update = OxmlElement('w:updateFields')
update.set(qn('w:val'), 'true')
settings.append(update)

os.makedirs(os.path.dirname(OUT), exist_ok=True)
cp = doc.core_properties
cp.title = '鸿蒙高级应用开发工程师认证-期末大作业报告-智舍联动'
cp.subject = 'HarmonyOS 智能宿舍自动化规则编排 App'
cp.author = '杨帆'
cp.last_modified_by = '杨帆'
cp.keywords = 'HarmonyOS; ArkTS; ArkUI; 规则引擎; Preferences; 单元测试'
cp.comments = '智舍联动 LinkLab 期末大作业个人报告'
doc.save(OUT)
print('saved', OUT)
print('paragraphs', len(doc.paragraphs), 'tables', len(doc.tables), 'sections', len(doc.sections))
