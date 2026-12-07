from PIL import Image, ImageDraw, ImageFont
import os, textwrap

OUT = r'D:\Users\Lenovo\Documents\deepseek-harness\default-workspace\LinkLab\docs'
os.makedirs(OUT, exist_ok=True)
FONT = r'C:\Windows\Fonts\msyh.ttc'
FONT_BOLD = r'C:\Windows\Fonts\msyhbd.ttc'
MONO = r'C:\Windows\Fonts\consola.ttf'
CN = lambda size: ImageFont.truetype(FONT, size)
CNB = lambda size: ImageFont.truetype(FONT_BOLD, size)
MONOF = lambda size: ImageFont.truetype(MONO, size)

BG = '#F4F8FB'
NAVY = '#0B2136'
INK = '#193247'
MUTED = '#5F7486'
CYAN = '#0FA88E'
CYAN_L = '#E4F7F2'
BLUE = '#3A7BD5'
BLUE_L = '#E8F0FC'
AMBER = '#D88A2D'
AMBER_L = '#FFF3E1'
LINE = '#B9CBD8'
WHITE = '#FFFFFF'


def rounded(d, box, r=18, fill=WHITE, outline=LINE, width=2):
    d.rounded_rectangle(box, radius=r, fill=fill, outline=outline, width=width)


def text(d, xy, s, font, fill=INK, anchor='la', spacing=8, align='left', maxw=None):
    if maxw:
        lines = []
        for para in s.split('\n'):
            if not para:
                lines.append('')
                continue
            cur = ''
            for ch in para:
                if d.textlength(cur + ch, font=font) <= maxw:
                    cur += ch
                else:
                    lines.append(cur)
                    cur = ch
            lines.append(cur)
        s = '\n'.join(lines)
    d.multiline_text(xy, s, font=font, fill=fill, anchor=anchor, spacing=spacing, align=align)


def arrow(d, p1, p2, color=CYAN, width=4, label=None, lfont=None, lpos=None):
    d.line([p1, p2], fill=color, width=width)
    import math
    ang = math.atan2(p2[1]-p1[1], p2[0]-p1[0])
    L = 14
    for a in (ang + math.pi/6, ang - math.pi/6):
        d.line([p2, (p2[0] + L*math.cos(a), p2[1] + L*math.sin(a))], fill=color, width=width)
    if label:
        x, y = lpos if lpos else ((p1[0]+p2[0])//2, (p1[1]+p2[1])//2)
        tw = d.textlength(label, font=lfont or CN(20))
        d.rounded_rectangle([x-tw/2-8, y-16, x+tw/2+8, y+16], radius=8, fill=BG)
        d.text((x, y), label, font=lfont or CN(20), fill=MUTED, anchor='mm')


def chip(d, xy, s, fill, fg=INK, font=None, padx=10, pady=6):
    font = font or CN(18)
    w = d.textlength(s, font=font)
    h = font.size + pady*2
    d.rounded_rectangle([xy[0], xy[1], xy[0]+w+padx*2, xy[1]+h], radius=h/2, fill=fill)
    d.text((xy[0]+padx, xy[1]+pady-1), s, font=font, fill=fg)
    return w + padx*2


# ---------------- architecture ----------------
W, H = 1800, 1180
img = Image.new('RGB', (W, H), BG)
d = ImageDraw.Draw(img)
d.text((90, 55), '智舍联动 · 系统整体架构', font=CNB(46), fill=NAVY)
d.text((92, 120), '表现层 / 状态与用例层 / 领域引擎层 / 数据持久层，四层单向依赖', font=CN(22), fill=MUTED)

# vertical owner badge
badge = [1580, 180, 1712, 1020]
rounded(d, badge, r=20, fill=NAVY, outline=NAVY)
d.multiline_text((1646, 235), '本\n人\n负\n责\n\n全\n部\n模\n块', font=CNB(26), fill=WHITE, spacing=10, align='center')

def layer(y, h, title, sub, color, light):
    d.rounded_rectangle([70, y, 1550, y+h], radius=22, fill=light, outline=color, width=2)
    d.rectangle([70, y, 82, y+h], fill=color)
    d.text((104, y+18), title, font=CNB(26), fill=color)
    d.text((104, y+56), sub, font=CN(18), fill=MUTED)
    return y

# layer 1
y1 = layer(175, 180, '表现层 · ArkUI', '页面、组件与交互反馈', BLUE, BLUE_L)
boxes1 = [
    ('总览页', '环境滑块 / 设备卡片 / 最近结果'),
    ('规则页', '规则列表 / 启停 / 编辑入口'),
    ('演练页', 'Mock 场景 / 执行顺序 / 冲突'),
    ('日志页', '历史记录 / 展开 / 清空'),
    ('规则编辑 Sheet', '条件 / 动作 / 优先级 / 校验')
]
x = 120
for title, sub in boxes1:
    rounded(d, [x, y1+86, x+266, y1+156], r=14, fill=WHITE, outline='#C9DAE8')
    d.text((x+16, y1+96), title, font=CNB(20), fill=NAVY)
    text(d, (x+16, y1+124), sub, CN(15), MUTED, maxw=236, spacing=4)
    x += 280

# layer 2
y2 = layer(395, 190, '状态与用例层 · ArkTS', '页面状态、用例编排、事件通信', CYAN, CYAN_L)
boxes2 = [
    ('Index @State', '规则 / 设备 / 环境 / 日志\n结果 / 编辑草稿 / 提示'),
    ('LinkLabStore', '初始化 / CRUD / 运行 / 持久化\n场景应用 / 日志裁剪'),
    ('RuleEventBus', '@ohos.events.emitter\n发布 rule-executed 事件'),
    ('PreferencesStore', 'Preferences 读写封装\n初始化 / put / flush'),
]
x = 135
for title, sub in boxes2:
    rounded(d, [x, y2+94, x+330, y2+170], r=14, fill=WHITE, outline='#BFE5DC')
    d.text((x+16, y2+104), title, font=CNB(21), fill=NAVY)
    text(d, (x+16, y2+134), sub, CN(15), MUTED, maxw=300, spacing=4)
    x += 350

# layer 3
y3 = layer(625, 210, '领域引擎层 · 纯 ArkTS 逻辑', '可脱离 UI 独立单元测试', AMBER, AMBER_L)
boxes3 = [
    ('RuleEngine.runRules', '启用筛选 / 优先级排序 / 条件求值\n设备占用 / 冲突覆盖 / 执行步骤'),
    ('validateRule / evaluate', '字段合法性 / 阈值范围 / 重复动作\nAND / OR 条件判定'),
    ('StateCodec', 'JSON 编解码 / 版本检查\n损坏修复 / 环境钳制'),
    ('执行结果模型', 'ExecutionResult / ExecutionLog\nExecutionStep / ConflictRecord')
]
x = 120
for title, sub in boxes3:
    rounded(d, [x, y3+96, x+330, y3+186], r=14, fill=WHITE, outline='#EBCB9C')
    d.text((x+16, y3+106), title, font=CNB(21), fill=NAVY)
    text(d, (x+16, y3+138), sub, CN(15), MUTED, maxw=300, spacing=4)
    x += 350

# layer 4
y4 = layer(875, 165, '数据持久层 · 本地存档', '应用退出后仍可恢复', '#7A5AF8', '#F0ECFF')
rounded(d, [120, y4+88, 680, y4+142], r=14, fill=WHITE, outline='#D8CEF9')
d.text((140, y4+98), 'Preferences  :  linklab_preferences', font=CNB(21), fill=NAVY)
text(d, (140, y4+124), 'key = linklab_state_v1，value = 完整 JSON 存档', CN(15), MUTED)
rounded(d, [720, y4+88, 1480, y4+142], r=14, fill=WHITE, outline='#D8CEF9')
d.text((740, y4+98), '存档内容', font=CNB(21), fill=NAVY)
text(d, (740, y4+124), 'schemaVersion + rules + devices + environment + scenarios + logs + lastScenario', CN(15), MUTED)

# arrows and annotations
arrow(d, (760, 355), (760, 395), BLUE, 5, 'setState / onClick', CN(17), (930, 374))
arrow(d, (760, 585), (760, 625), CYAN, 5, '调用用例', CN(17), (885, 604))
arrow(d, (760, 835), (760, 875), AMBER, 5, '校验 / 计算 / 编解码', CN(17), (960, 854))
arrow(d, (1060, 875), (1060, 835), '#7A5AF8', 4, '读取 / 恢复', CN(17), (1185, 854))
arrow(d, (1060, 625), (1060, 585), AMBER, 4, '返回结果 / 日志', CN(17), (1205, 604))
arrow(d, (1060, 395), (1060, 355), CYAN, 4, 'syncFromStore', CN(17), (1185, 374))

d.text((90, 1090), '典型数据流：拖动温度滑块 → Index.onMetricChange → LinkLabStore.setEnvironment → runRules → 冲突裁决 → 设备快照/ExecutionLog → Preferences.flush → UI 刷新', font=CN(19), fill=NAVY)
d.text((90, 1128), '独立完成：杨帆（20230313222）同时负责页面、状态、规则引擎、持久化、测试与文档。', font=CN(18), fill=MUTED)
img.save(os.path.join(OUT, 'architecture.png'))

# ---------------- flow ----------------
W, H = 1500, 1400
img = Image.new('RGB', (W, H), BG)
d = ImageDraw.Draw(img)
d.text((80, 45), '智舍联动 · 规则执行与冲突裁决流程', font=CNB(44), fill=NAVY)
d.text((82, 108), '从传感器输入到设备动作、执行日志和本地存档', font=CN(22), fill=MUTED)

cx = 750
# helper for process box
def proc(y, title, sub='', color=CYAN, h=86, w=720):
    rounded(d, [cx-w//2, y, cx+w//2, y+h], r=16, fill=WHITE, outline=color, width=2)
    d.text((cx-w//2+22, y+12), title, font=CNB(21), fill=NAVY)
    if sub:
        text(d, (cx-w//2+22, y+44), sub, CN(16), MUTED, maxw=w-44, spacing=4)
    return y+h

def decision(y, title, sub='', h=92):
    w = 720
    d.polygon([(cx, y), (cx+w//2, y+h//2), (cx, y+h), (cx-w//2, y+h//2)], fill=WHITE, outline=AMBER, width=2)
    d.text((cx, y+26), title, font=CNB(20), fill=NAVY, anchor='mm')
    if sub:
        d.text((cx, y+54), sub, font=CN(15), fill=MUTED, anchor='mm')
    return y+h

y = 150
b = proc(y, '① 用户操作', '拖动环境滑块 / 点击“运行一次联动” / 载入 Mock 场景', BLUE, 88)
arrow(d, (cx, b), (cx, b+35), BLUE)
y = b + 35
b = proc(y, '② 读取当前上下文', 'rules[]、devices[]、environment；Index 已持有不可变快照', CYAN, 88)
arrow(d, (cx, b), (cx, b+30), CYAN)
y = b + 30
b = proc(y, '③ 过滤并排序启用规则', 'enabled = true；priority 降序；createdAt 升序；id 字典序兜底', CYAN, 88)
arrow(d, (cx, b), (cx, b+30), CYAN)
y = b + 30
b = proc(y, '④ 逐条求值', 'AND：全部条件为真；OR：任一条件为真；非法条件返回 false', CYAN, 88)
arrow(d, (cx, b), (cx, b+30), CYAN)
y = b + 30
b = decision(y, '条件是否命中？', '未命中则记录 matched=false，继续下一条')
# no branch right
d.line([(cx+360, y+46), (1160, y+46)], fill=MUTED, width=3)
d.text((900, y+22), '否：下一条规则', font=CN(16), fill=MUTED)
d.line([(1160, y+46), (1160, y+230)], fill=MUTED, width=3)
d.line([(1160, y+230), (cx+360, y+230)], fill=MUTED, width=3)
arrow(d, (cx+360, y+230), (cx+360, y+265), MUTED, 3)
d.text((1180, y+120), '直到遍历完', font=CN(16), fill=MUTED)
# yes down
arrow(d, (cx, b), (cx, b+25), CYAN)
d.text((cx+15, b+4), '是', font=CNB(18), fill=CYAN)
y = b + 25
b = proc(y, '⑤ 处理设备动作', '每个动作映射到 DeviceType；设备不在线 → 记异常冲突并跳过', CYAN, 88)
arrow(d, (cx, b), (cx, b+26), CYAN)
y = b + 26
b = decision(y, '设备已被更高优先级规则占用？', '比较 priority；相同则比较 createdAt；再相同比较 id')
arrow(d, (cx, b), (cx, b+26), CYAN)
d.text((cx+15, b+2), '否', font=CNB(18), fill=CYAN)
y = b + 26
b = proc(y, '⑥ 执行动作并记录步骤', '更新 isOn / level / target；生成 ExecutionStep（序号、规则、前后状态）', CYAN, 96)
# conflict branch left
d.line([(cx-360, y-70), (300, y-70)], fill=AMBER, width=3)
d.text((330, y-96), '是：保留高优先级动作', font=CN(16), fill=AMBER)
d.line([(300, y-70), (300, y+40)], fill=AMBER, width=3)
d.line([(300, y+40), (cx-360, y+40)], fill=AMBER, width=3)
arrow(d, (cx-360, y+40), (cx-360, y+88), AMBER, 3)
d.text((315, y+48), '写入 ConflictRecord', font=CN(15), fill=AMBER)
# back to loop after action
arrow(d, (cx, b), (cx, b+30), CYAN)
y = b + 30
b = proc(y, '⑦ 还有未处理动作/规则？', '按排序继续下一条；所有动作处理完后生成结果', CYAN, 80)
d.line([(cx+360, y+40), (1160, y+40)], fill=CYAN, width=3)
d.line([(1160, y+40), (1160, y-530)], fill=CYAN, width=3)
d.line([(1160, y-530), (cx+360, y-530)], fill=CYAN, width=3)
arrow(d, (cx+360, y-530), (cx+360, y-500), CYAN, 3)
d.text((1180, y-280), '是：继续', font=CN(16), fill=CYAN)
arrow(d, (cx, b), (cx, b+30), CYAN)
y = b + 30
b = proc(y, '⑧ 生成执行结果与日志', 'summary、evaluations、steps、conflicts；日志最多保留 30 条', '#7A5AF8', 90)
arrow(d, (cx, b), (cx, b+30), '#7A5AF8')
y = b + 30
b = proc(y, '⑨ 事件通知 + 本地持久化', 'emit rule-executed；encodeState → Preferences.put → flush', '#7A5AF8', 90)
arrow(d, (cx, b), (cx, b+30), '#7A5AF8')
y = b + 30
b = proc(y, '⑩ 页面刷新', 'syncFromStore：结果面板、设备状态、日志列表同步更新', BLUE, 90)
arrow(d, (cx, b), (cx, b+30), BLUE)
y = b + 30
rounded(d, [cx-180, y, cx+180, y+58], r=29, fill=NAVY, outline=NAVY)
d.text((cx, y+29), '结束 / 等待下一次输入', font=CNB(20), fill=WHITE, anchor='mm')

img.save(os.path.join(OUT, 'flow.png'))
print('diagrams done')
