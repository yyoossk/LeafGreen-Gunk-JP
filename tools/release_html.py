"""ブログ用 HTML の 版・CRC・更新履歴を 新しくする
   python3 release_html.py 今の.html 出力.html   （新しい内容は docs/next_release.txt・docs/crc.txt から 読む）"""
import re,sys,os,datetime
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','docs')
rows=[l.split() for l in open(R+'/crc.txt',encoding='utf-8') if l.startswith('v')]; (ov,o1,o2),(nv,n1,n2)=rows[-2:]
note=''.join(l.strip() for l in open(R+'/next_release.txt',encoding='utf-8') if l.strip() and l[0]!='#')
s=open(sys.argv[1],encoding='utf-8').read()
if nv in s: sys.exit(f'もう {nv} に なっている HTML です')
i=s.find('更新履歴</h2>'); assert i>0,'「更新履歴」の 見出しが 見つからない'
a,b=s[:i],s[i:]
assert ov in a and o1 in a and o2 in a,f'{ov}（{o1}・{o2}）の HTML では ない'
for x,y in((ov,nv),(ov[1:],nv[1:]),(o1,n1),(o2,n2)): a=a.replace(x,y)
a=re.sub(r'(きんのたまが\s*もらえた)(?=</li>)',r'\1（1回だけにした。負けたら、ほかのトレーナーと同じようにまた戦える）',a)
k=b.find('<li><b>'+ov+'</b>'); assert k>0,'更新履歴に '+ov+' が ない'
d=datetime.datetime.now(datetime.timezone(datetime.timedelta(hours=9)))
b=b[:k]+f'<li><b>{nv}</b>（{d.year}年{d.month}月{d.day}日）：{note}</li>'+b[k:]
open(sys.argv[2],'w',encoding='utf-8').write(a+b); print('HTML を 新しくした：',ov,'→',nv)
