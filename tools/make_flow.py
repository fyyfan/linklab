from PIL import Image, ImageDraw, ImageFont
import os, math

OUT = r'D:\Users\Lenovo\Documents\deepseek-harness\default-workspace\LinkLab\docs'
FONT = r'C:\Windows\Fonts\msyh.ttc'
FONT_BOLD = r'C:\Windows\Fonts\msyhbd.ttc'
CN = lambda s: ImageFont.truetype(FONT, s)
CNB = lambda s: ImageFont.truetype(FONT_BOLD, s)
BG='#F4F8FB'; NAVY='#0B2136'; INK='#193247'; MUTED='#5F7486'
CYAN='#0FA88E'; BLUE='#3A7BD5'; AMBER='#D88A2D'; PURPLE='#7A5AF8'; WHITE='#FFFFFF'

W,H=1500,1700
img=Image.new('RGB',(W,H),BG); d=ImageDraw.Draw(img)
d.text((75,40),'智舍联动 · 规则执行与冲突裁决流程',font=CNB(44),fill=NAVY)
d.text((77,104),'从传感器输入到设备动作、执行日志和本地存档',font=CN(22),fill=MUTED)

cx=745
def text(xy,s,font,fill=INK,anchor='la',maxw=None,spacing=5):
    if maxw:
        out=[]
        for para in s.split('\n'):
            cur=''
            for ch in para:
                if d.textlength(cur+ch,font=font)<=maxw: cur+=ch
                else: out.append(cur); cur=ch
            out.append(cur)
        s='\n'.join(out)
    d.multiline_text(xy,s,font=font,fill=fill,anchor=anchor,spacing=spacing)

def proc(y,title,sub='',color=CYAN,h=92,w=760):
    d.rounded_rectangle([cx-w//2,y,cx+w//2,y+h],radius=16,fill=WHITE,outline=color,width=2)
    d.text((cx-w//2+20,y+10),title,font=CNB(21),fill=NAVY)
    if sub: text((cx-w//2+20,y+43),sub,CN(16),MUTED,maxw=w-40)
    return y+h

def diamond(y,title,sub='',h=94,w=760):
    d.polygon([(cx,y),(cx+w//2,y+h//2),(cx,y+h),(cx-w//2,y+h//2)],fill=WHITE,outline=AMBER,width=2)
    d.text((cx,y+24),title,font=CNB(20),fill=NAVY,anchor='mm')
    if sub: d.text((cx,y+53),sub,font=CN(15),fill=MUTED,anchor='mm')
    return y+h

def arrow(p1,p2,color=CYAN,width=4):
    d.line([p1,p2],fill=color,width=width)
    ang=math.atan2(p2[1]-p1[1],p2[0]-p1[0]); L=13
    for a in (ang+math.pi/6,ang-math.pi/6):
        d.line([p2,(p2[0]+L*math.cos(a),p2[1]+L*math.sin(a))],fill=color,width=width)

def label(x,y,s,color=MUTED,font=None):
    font=font or CN(16); tw=d.textlength(s,font=font)
    d.rounded_rectangle([x-tw/2-8,y-15,x+tw/2+8,y+15],radius=8,fill=BG)
    d.text((x,y),s,font=font,fill=color,anchor='mm')

y=145
b=proc(y,'① 用户操作','拖动环境滑块 / 点击“运行一次联动” / 载入 Mock 场景',BLUE,88); arrow((cx,b),(cx,b+28),BLUE); y=b+28
b=proc(y,'② 读取当前上下文','rules[]、devices[]、environment；Index 已持有当前快照',CYAN,88); arrow((cx,b),(cx,b+28),CYAN); y=b+28
b=proc(y,'③ 过滤并排序启用规则','enabled = true；priority 降序；createdAt 升序；id 字典序兜底',CYAN,88); arrow((cx,b),(cx,b+28),CYAN); y=b+28
b=proc(y,'④ 逐条求值','AND：全部条件为真；OR：任一条件为真；非法条件返回 false',CYAN,88); arrow((cx,b),(cx,b+26),CYAN); y=b+26
b=diamond(y,'条件是否命中？','未命中则记录 matched=false，继续下一条'); 
# no branch right to loop
d.line([(cx+380,y+47),(1140,y+47)],fill=MUTED,width=3)
d.line([(1140,y+47),(1140,y+240)],fill=MUTED,width=3)
d.line([(1140,y+240),(cx+380,y+240)],fill=MUTED,width=3)
arrow((cx+380,y+240),(cx+380,y+270),MUTED,3)
d.text((900,y+20),'否：下一条规则',font=CN(16),fill=MUTED)
d.text((1152,y+120),'直到遍历完',font=CN(16),fill=MUTED)
arrow((cx,b),(cx,b+24),CYAN); d.text((cx+20,b+2),'是',font=CNB(18),fill=CYAN); y=b+24
b=proc(y,'⑤ 处理设备动作','每个动作映射到 DeviceType；设备不在线 → 记异常冲突并跳过',CYAN,90); arrow((cx,b),(cx,b+24),CYAN); y=b+24
b=diamond(y,'设备已被更高优先级规则占用？','比较 priority；相同则比较 createdAt；再相同比较 id')
# conflict branch left
d.line([(cx-380,y+47),(280,y+47)],fill=AMBER,width=3)
d.line([(280,y+47),(280,y+160)],fill=AMBER,width=3)
d.line([(280,y+160),(cx-380,y+160)],fill=AMBER,width=3)
arrow((cx-380,y+160),(cx-380,y+196),AMBER,3)
d.text((62,y+56),'是：保留高优先级动作',font=CN(15),fill=AMBER)
d.text((62,y+108),'写入 ConflictRecord',font=CN(15),fill=AMBER)
d.text((cx+24,y+72),'否',font=CNB(18),fill=CYAN)
arrow((cx,b),(cx,b+24),CYAN); y=b+24
b=proc(y,'⑥ 执行动作并记录步骤','更新 isOn / level / target；生成 ExecutionStep（序号、规则、前后状态）',CYAN,96); arrow((cx,b),(cx,b+28),CYAN); y=b+28
b=proc(y,'⑦ 还有未处理动作 / 规则？','按排序继续下一条；所有动作处理完后生成结果',CYAN,84)
# loop right from step7 to decision (top of condition decision)
d.line([(cx+380,y+42),(1140,y+42)],fill=CYAN,width=3)
d.line([(1140,y+42),(1140,540)],fill=CYAN,width=3)
d.line([(1140,540),(cx+380,540)],fill=CYAN,width=3)
arrow((cx+380,540),(cx+380,508),CYAN,3)
d.text((1152,y-2),'是：继续',font=CN(16),fill=CYAN)
arrow((cx,b),(cx,b+28),CYAN); y=b+28
b=proc(y,'⑧ 生成执行结果与日志','summary、evaluations、steps、conflicts；日志最多保留 30 条',PURPLE,90); arrow((cx,b),(cx,b+28),PURPLE); y=b+28
b=proc(y,'⑨ 事件通知 + 本地持久化','emit rule-executed；encodeState → Preferences.put → flush',PURPLE,92); arrow((cx,b),(cx,b+28),PURPLE); y=b+28
b=proc(y,'⑩ 页面刷新','syncFromStore：结果面板、设备状态、日志列表同步更新',BLUE,88); arrow((cx,b),(cx,b+28),BLUE); y=b+28
d.rounded_rectangle([cx-190,y,cx+190,y+58],radius=29,fill=NAVY,outline=NAVY)
d.text((cx,y+29),'结束 / 等待下一次输入',font=CNB(20),fill=WHITE,anchor='mm')
img.save(os.path.join(OUT,'flow.png'))
print('flow done',H)

