from PIL import Image, ImageDraw, ImageFont
import os
base=r'D:\Users\Lenovo\Documents\deepseek-harness\default-workspace\LinkLab\docs'
files=['screenshot-home.png','screenshot-rules.png','screenshot-simulation.png']
labels=['① 总览：环境舱、设备与联动态势','② 规则：5 条规则与优先级','③ 演练：场景与冲突摘要']
font=ImageFont.truetype(r'C:\Windows\Fonts\msyhbd.ttc',26)
ims=[Image.open(os.path.join(base,f)) for f in files]
w=520; h=int(ims[0].height*w/ims[0].width)
canvas=Image.new('RGB',(3*w+80, h+90),'#F4F8FB')
d=ImageDraw.Draw(canvas)
for i,im in enumerate(ims):
    x=20+i*(w+20); y=20
    canvas.paste(im.resize((w,h),Image.LANCZOS),(x,y))
    d.text((x, h+42),labels[i],font=font,fill='#0B2136')
canvas.save(os.path.join(base,'screens.png'))
print(canvas.size)
