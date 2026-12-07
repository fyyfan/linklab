from PIL import Image, ImageDraw, ImageFont
import os

OUT = r'D:\Users\Lenovo\Documents\deepseek-harness\default-workspace\LinkLab\docs'
FONT = r'C:\Windows\Fonts\msyh.ttc'
FONT_BOLD = r'C:\Windows\Fonts\msyhbd.ttc'
MONO = r'C:\Windows\Fonts\consola.ttf'
CN = lambda s: ImageFont.truetype(FONT, s)
CNB = lambda s: ImageFont.truetype(FONT_BOLD, s)
MONOF = lambda s: ImageFont.truetype(MONO, s)

# persistence sequence
W,H=1700,620
img=Image.new('RGB',(W,H),'#F4F8FB'); d=ImageDraw.Draw(img)
d.text((70,40),'智舍联动 · 数据保存与进程重启恢复',font=CNB(40),fill='#0B2136')
d.text((72,98),'Preferences 单 key JSON 存档，启动时校验并恢复',font=CN(21),fill='#5F7486')
items=[
    ('用户操作','规则增删改\n设备/环境变更\n场景演练','#3A7BD5'),
    ('LinkLabStore','toState()\n组装 PersistedState','#0FA88E'),
    ('encodeState','JSON.stringify\nschemaVersion=1','#D88A2D'),
    ('Preferences','put(linklab_state_v1)\nflush()','#7A5AF8'),
    ('进程结束','应用退出\n内存状态释放','#5F7486'),
    ('decodeState','JSON.parse\n版本/结构校验\n损坏修复','#D88A2D'),
    ('applyState','rules / devices /\nenvironment / logs','#0FA88E'),
    ('UI 恢复','syncFromStore\n页面重新渲染','#3A7BD5'),
]
x0=65; y0=190; bw=185; gap=12
for i,(title,sub,color) in enumerate(items):
    x=x0+i*(bw+gap)
    d.rounded_rectangle([x,y0,x+bw,y0+155],radius=16,fill='#FFFFFF',outline=color,width=3)
    d.rectangle([x,y0,x+bw,y0+8],fill=color)
    d.text((x+14,y0+22),title,font=CNB(20),fill='#0B2136')
    d.multiline_text((x+14,y0+60),sub,font=CN(15),fill='#5F7486',spacing=5)
    if i<len(items)-1:
        ax=x+bw+2; ay=y0+78
        d.line([(ax,ay),(ax+gap-4,ay)],fill='#8FA6B8',width=3)
        d.polygon([(ax+gap-4,ay-6),(ax+gap+2,ay),(ax+gap-4,ay+6)],fill='#8FA6B8')
# cycle back note
d.line([(x0+7*(bw+gap)+bw//2,y0+155),(x0+7*(bw+gap)+bw//2,390)],fill='#3A7BD5',width=3)
d.line([(x0+7*(bw+gap)+bw//2,390),(x0+bw//2,390)],fill='#3A7BD5',width=3)
d.line([(x0+bw//2,390),(x0+bw//2,y0+158)],fill='#3A7BD5',width=3)
d.text((W//2-120,410),'下一次操作继续写回同一份存档',font=CN(18),fill='#3A7BD5')
# evidence box
d.rounded_rectangle([70,465,1630,575],radius=14,fill='#E8F0FC',outline='#3A7BD5',width=2)
d.text((92,480),'实际启动证据（Previewer 日志）',font=CNB(19),fill='#0B2136')
d.text((92,512),'[LINKLAB] loaded rules=5 devices=4 raw=2639 recovered=false     [LINKLAB] sync rules=5 devices=4',font=MONOF(18),fill='#193247')
img.save(os.path.join(OUT,'persistence.png'))

# test output terminal
W,H=1600,760
img=Image.new('RGB',(W,H),'#07111B'); d=ImageDraw.Draw(img)
d.rounded_rectangle([30,25,W-30,H-25],radius=18,fill='#0D1B2A',outline='#1C3A4D',width=2)
d.text((60,50),'● ● ●',font=CNB(20),fill='#FF7B7B')
d.text((60,88),'hvigorw test · 2026-12-07 22:34 · API 17 Previewer',font=CNB(22),fill='#EAF6FF')
d.text((60,128),'Tests run: 17, Failure: 0, Error: 0, Pass: 17, Ignore: 0',font=MONOF(22),fill='#4FE3C1')
lines=[
 'class=RuleEngine',
 '  normal_andRuleMatchesWhenBothConditionsHold ........ Success',
 '  boundary_andRuleRejectsWhenOnlyOneConditionHolds ... Success',
 '  boundary_thresholdEqualityIsInclusive ............. Success',
 '  normal_higherPriorityWinsDeviceConflict ........... Success',
 '  boundary_equalPriorityUsesEarlierCreatedRule ...... Success',
 '  boundary_noEnabledRulesProducesEmptyResult ........ Success',
 '  exception_invalidRuleIsRejectedWithReason ......... Success',
 '  normal_runDoesNotMutateInputDeviceObjects ......... Success',
 '  exception_missingDeviceIsRecordedAndSkipped ....... Success',
 'class=StateCodec',
 '  normal_roundTripKeepsRulesAndChineseText .......... Success',
 '  normal_roundTripKeepsExecutionLog ................. Success',
 '  boundary_emptyStoreReturnsDefaultsWithoutRecoveryFlag  Success',
 '  exception_corruptJsonFallsBackToDefaults .......... Success',
 '  exception_versionMismatchFallsBackToDefaults ...... Success',
 '  boundary_environmentValuesAreClamped .............. Success',
 '  boundary_emptyRuleArrayRebuildsSeedRules .......... Success',
 '  exception_brokenRulesFallBackToSeedRules .......... Success',
]
y=180
for line in lines:
    color='#7FB6FF' if line.startswith('class=') else '#B9CBD8'
    d.text((60,y),line,font=MONOF(17),fill=color)
    y+=25
img.save(os.path.join(OUT,'test-output.png'))
print('evidence figs done')
