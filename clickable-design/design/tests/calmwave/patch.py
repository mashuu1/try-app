import sys,re
f='design/screens.html';s=open(sys.argv[1]+'/calmwave/screens.html',encoding='utf-8',newline='').read()
def sub(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a[:80]);s=s.replace(a,b)
# the welcome page: the same colors, panel and small text as the pages after it
sub("/* The welcome page is record red, the color the wave leaves behind, in light and in dark. */\n","/* The welcome page comes into focus from top to bottom, like the opening. Its colors are those of every other page. */\n")
sub("#intro.hello{--bg:var(--acc);--ink:#fff;--mute:#fff;--card:#fff;--key:#161616;--onkey:#fff;color:#fff;transition:none}\n","")
sub(""".hello .brand [stroke="#e8352b"]{stroke:currentColor}.hello .said{color:#161616}\n.hello .lead{font-size:18px;font-weight:520}.hello .note{font:700 15px/1.38 Allo,sans-serif}\n""","")
sub("#intro{transition:background-color .35s;position","#intro{position")
sub("background:#fff;box-shadow:0 0 0 2px #161616}","background:#fff;box-shadow:0 0 0 2px var(--ink)}")
i=s.index("#phone.hello #bar,#phone.hello #homebar{");j=s.index("\n",i)+1;s=s[:i]+s[j:]
sub(" $('phone').classList.toggle('hello',n===0);asleep"," asleep")
# the wave: the sea swells up and rolls out of the top, and behind it is the page
sub("and a red wave lifts the raft away and fills the screen for the welcome page.","and one big wave lifts the raft away and rolls out of the top. Behind it is the empty welcome page.")
sub("and when the wave has filled the screen","and when the wave has left the screen")
sub("""<g><path fill="${RED}" d="${big}V2000H-436Z"/><path class="line" stroke-width="8.5" d="${big}"/></g>`""","""${['fill','bg'].map(c=>`<g><path fill="var(--${c})" d="${big}V2000H-436Z"/><path class="line" stroke-width="8.5" d="${big}"/></g>`).join('')}`""")
sub("tide=rest.pop(),","back=rest.pop(),tide=rest.pop(),")
sub("// the wave: one long swell that climbs from below the screen to above it. The raft floats on whichever water is higher.","// the wave: one long swell that climbs from below the screen to above it, with the page right behind its back. The raft floats on whichever water is higher.")
sub("const top=h+60-(h+120)*glide(ramp(o,.3,GONE)),run=","const climb=(a,b)=>h+60-(h+120)*glide(ramp(o,a,b)),top=climb(.25,1.25),run=")
sub("wet=o>.3,","wet=o>.25,")
sub("tide.style.display=wet?'':'none';if(wet)put(tide,`translate(${-run} ${top})`);","tide.style.display=back.style.display=wet?'':'none';if(wet){put(tide,`translate(${-run} ${top})`);put(back,`translate(${-(run+150)%436} ${climb(.5,GONE)})`)}")
open(f,'w',encoding='utf-8',newline='').write(s)
