import json, numpy as np, pandas as pd, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter
import matplotlib.dates as mdates

M=json.load(open('/home/user/NEW-GOLD-X9/build/metrics.json'))
df=pd.read_pickle('/home/user/NEW-GOLD-X9/build/trades.pkl')
C={'ink':'#0f172a','mut':'#64748b','grid':'#e2e8f0','pos':'#059669','neg':'#dc2626',
   'teal':'#0d9488','gold':'#d97706','blue':'#2563eb','violet':'#7c3aed','bg':'#ffffff'}
plt.rcParams.update({'figure.facecolor':C['bg'],'axes.facecolor':C['bg'],'savefig.facecolor':C['bg'],
 'font.size':9,'axes.edgecolor':'#cbd5e1','axes.labelcolor':C['ink'],'text.color':C['ink'],
 'xtick.color':C['mut'],'ytick.color':C['mut'],'axes.grid':True,'grid.color':C['grid'],
 'grid.linewidth':0.7,'axes.axisbelow':True,'axes.spines.top':False,'axes.spines.right':False})
OUT='/home/user/NEW-GOLD-X9/build/charts/'
def save(fig,name,pad=0.12):
    fig.savefig(OUT+name,dpi=190,bbox_inches='tight',pad_inches=pad); plt.close(fig)

# 1 equity
fig,ax=plt.subplots(figsize=(11,3.5))
ax.plot(df.close_time,df.equity,color=C['teal'],lw=1.5)
ax.fill_between(df.close_time,200,df.equity,color=C['teal'],alpha=.12)
ax.axhline(200,color=C['mut'],lw=.8,ls='--')
ax.set_ylabel('Equity (USD)'); ax.yaxis.set_major_formatter(FuncFormatter(lambda v,p:f'${v:,.0f}'))
ax.xaxis.set_major_formatter(mdates.DateFormatter('%b'))
ax.set_title('Equity curve - closed trades (start $200)',loc='left',fontsize=10,color=C['ink'],fontweight='bold')
save(fig,'equity.png')

# 2 drawdown
fig,ax=plt.subplots(figsize=(11,2.3))
ax.fill_between(df.close_time,df.dd_pct,0,color=C['neg'],alpha=.25)
ax.plot(df.close_time,df.dd_pct,color=C['neg'],lw=1)
ax.set_ylabel('Drawdown %'); ax.set_ylim(min(df.dd_pct.min()*1.1,-1),0.5)
ax.xaxis.set_major_formatter(mdates.DateFormatter('%b'))
ax.set_title(f'Underwater curve - max {M["max_dd_pct"]:.1f}%',loc='left',fontsize=10,fontweight='bold')
save(fig,'drawdown.png')

# 3 monthly
mo=M['monthly']; labels=[m['ym'][2:] for m in mo]; vals=[m['net'] for m in mo]
fig,ax=plt.subplots(figsize=(11,3.1))
cols=[C['pos'] if v>=0 else C['neg'] for v in vals]
b=ax.bar(labels,vals,color=cols,width=.62)
ax.axhline(0,color=C['ink'],lw=.8)
for r,v in zip(b,vals):
    ax.annotate(f'{v:+.0f}',(r.get_x()+r.get_width()/2,v),ha='center',
                va='bottom' if v>=0 else 'top',fontsize=7.5,
                xytext=(0,3 if v>=0 else -3),textcoords='offset points',color=C['ink'])
ax.set_ylabel('Net P/L (USD)')
ax.set_title(f'Monthly performance - {M["losing_months"]} losing months out of {len(mo)}',
             loc='left',fontsize=10,fontweight='bold')
save(fig,'monthly.png')

# 4 strategy
st=M['strat']
fig,ax=plt.subplots(figsize=(7.6,3.4))
names=[s['name'] for s in st][::-1]; nets=[s['net'] for s in st][::-1]
cols=[C['pos'] if v>=0 else C['neg'] for v in nets]
bars=ax.barh(names,nets,color=cols,height=.62)
for r,s in zip(bars,st[::-1]):
    ax.annotate(f"{s['net']:+.0f}  |  PF {s['pf']:.2f}  |  {s['trades']}t" if s['pf'] else f"{s['net']:+.0f}",
                (r.get_width(),r.get_y()+r.get_height()/2),va='center',
                ha='left' if r.get_width()>=0 else 'right',
                xytext=(4 if r.get_width()>=0 else -4,0),textcoords='offset points',fontsize=7.5)
ax.axvline(0,color=C['ink'],lw=.8); ax.set_xlabel('Net P/L (USD)')
ax.set_title('Net profit by strategy (S9 disabled in this run)',loc='left',fontsize=10,fontweight='bold')
ax.set_xlim(min(nets)*4.2 if min(nets)<0 else 0, max(nets)*1.55)
save(fig,'strategy.png')

# 5 loss histogram
losses=-df.loc[df.net<0,'net'].values
fig,ax=plt.subplots(figsize=(7.6,3.0))
ax.hist(losses,bins=np.arange(0,23,1),color=C['neg'],alpha=.85)
ax.axvline(14,color=C['gold'],lw=1.6,ls='--')
ax.annotate('money stop $14',(15.0,380),color=C['gold'],fontsize=8)
ax.set_xlabel('Loss size (USD)'); ax.set_ylabel('Trades')
ax.set_title(f'Loss distribution - {M["losses"]} losses | avg -${M["avg_loss"]:.2f} | worst -${abs(M["largest_loss"]):.2f}',
             loc='left',fontsize=9.5,fontweight='bold')
save(fig,'loss_hist.png')

# 6 hours
hr=M['hourly']
fig,ax=plt.subplots(figsize=(11,2.8))
cols=[C['pos'] if h['net']>=0 else C['neg'] for h in hr]
ax.bar([f"{h['hour']:02d}" for h in hr],[h['net'] for h in hr],color=cols,width=.7)
ax.axhline(0,color=C['ink'],lw=.8); ax.set_ylabel('Net P/L')
ax.set_title('Net P/L by close hour (server time)',loc='left',fontsize=10,fontweight='bold')
save(fig,'hours.png')

# 7 weekday
dw=M['dow']; nm=['Mon','Tue','Wed','Thu','Fri','Sat','Sun']
fig,ax=plt.subplots(figsize=(6.2,2.6))
cols=[C['pos'] if d['net']>=0 else C['neg'] for d in dw]
ax.bar([nm[d['d']] for d in dw],[d['net'] for d in dw],color=cols,width=.6)
ax.axhline(0,color=C['ink'],lw=.8); ax.set_ylabel('Net P/L')
ax.set_title('Net P/L by weekday',loc='left',fontsize=9.5,fontweight='bold')
save(fig,'weekday.png')

# 8 rolling expectancy
r=df.net.rolling(60).mean()
fig,ax=plt.subplots(figsize=(11,2.4))
ax.plot(df.close_time,r,color=C['blue'],lw=1.2)
ax.axhline(0,color=C['neg'],lw=.9,ls='--')
ax.set_ylabel('$/trade (60)')
ax.xaxis.set_major_formatter(mdates.DateFormatter('%b'))
ax.set_title('Rolling 60-trade expectancy - stability of the edge',loc='left',fontsize=10,fontweight='bold')
save(fig,'rolling.png')

# 9 duration
h=(df.duration_min/60).clip(upper=8)
fig,ax=plt.subplots(figsize=(6.2,2.6))
ax.hist(h,bins=np.arange(0,8.25,.25),color=C['teal'],alpha=.85)
ax.set_xlabel('Holding time (hours, capped at 8)'); ax.set_ylabel('Trades')
ax.set_title(f'Average hold {M["avg_hold_min"]:.0f} min',loc='left',fontsize=9.5,fontweight='bold')
save(fig,'duration.png')

# 10 compare A vs B
A=dict(net=2057.65,pf=1.30,wr=89.4,avg_l=37.54,dd=565.31,ddp=28.8,rec=3.64,worst=143.26,mdd=1750,hold=3.28,be=86.7)
B=dict(net=M['net'],pf=M['pf'],wr=M['wr'],avg_l=M['avg_loss'],dd=M['max_dd'],ddp=M['max_dd_pct'],
       rec=M['recovery_factor'],worst=abs(M['largest_loss']),mdd=M['n'],hold=M['avg_hold_min']/60,be=M['be_wr'])
fig,axes=plt.subplots(1,2,figsize=(11,2.9))
ax=axes[0]
x=np.arange(4); w=.36
pairs=[('Avg loss',A['avg_l'],B['avg_l']),('Worst loss',A['worst'],B['worst']),
       ('Max DD $',A['dd'],B['dd']),('DD %',A['ddp'],B['ddp'])]
ax.bar(x-w/2,[p[1] for p in pairs],w,label='Run A (no stop)',color='#94a3b8')
ax.bar(x+w/2,[p[2] for p in pairs],w,label='Run B (stop $14)',color=C['teal'])
ax.set_xticks(x); ax.set_xticklabels([p[0] for p in pairs],fontsize=8)
ax.legend(fontsize=7,frameon=False); ax.set_title('Dollar risk: A vs B',loc='left',fontsize=9.5,fontweight='bold')
ax=axes[1]
pairs2=[('PF x100',A['pf']*100,B['pf']*100),('Recovery x10',A['rec']*10,B['rec']*10),
        ('Win rate %',A['wr'],B['wr']),('BE WR %',A['be'],B['be'])]
ax.bar(x-w/2,[p[1] for p in pairs2],w,color='#94a3b8',label='Run A')
ax.bar(x+w/2,[p[2] for p in pairs2],w,color=C['gold'],label='Run B')
ax.set_xticks(x); ax.set_xticklabels([p[0] for p in pairs2],fontsize=8)
ax.legend(fontsize=7,frameon=False); ax.set_title('Quality ratios: A vs B',loc='left',fontsize=9.5,fontweight='bold')
save(fig,'compare.png')

# 11 monte carlo DD
rng=np.random.default_rng(7); arr=df.net.values; mdd=[]
for _ in range(3000):
    s=rng.permutation(arr); c=np.cumsum(s); mdd.append(float(-(c-np.maximum.accumulate(c)).min()))
mdd=np.array(mdd)
fig,ax=plt.subplots(figsize=(7.6,2.8))
ax.hist(mdd,bins=40,color=C['violet'],alpha=.75)
ax.axvline(M['max_dd'],color=C['neg'],lw=1.6,ls='--')
ax.annotate(f"actual ${M['max_dd']:.0f}",(M['max_dd']+8,ax.get_ylim()[1]*.85),color=C['neg'],fontsize=8)
ax.axvline(np.percentile(mdd,95),color=C['gold'],lw=1.3,ls=':')
ax.annotate(f"95% ${np.percentile(mdd,95):.0f}",(np.percentile(mdd,95)+8,ax.get_ylim()[1]*.7),color=C['gold'],fontsize=8)
ax.set_xlabel('Max drawdown (USD) over the same 1,875 trades, order randomised')
ax.set_ylabel('Simulations')
ax.set_title('Monte Carlo - distribution of the drawdown you could have got',loc='left',fontsize=9.5,fontweight='bold')
save(fig,'mc_dd.png')

# 12 donut
fig,ax=plt.subplots(figsize=(3.6,3.0))
vals=[M['wins'],M['losses']]
ax.pie(vals,colors=[C['pos'],C['neg']],startangle=90,counterclock=False,
       wedgeprops=dict(width=.34,edgecolor='white',linewidth=2))
ax.text(0,0.08,f"{M['wr']:.1f}%",ha='center',va='center',fontsize=15,fontweight='bold')
ax.text(0,-0.18,'win rate',ha='center',va='center',fontsize=7.5,color=C['mut'])
ax.set_title(f"{M['wins']} W / {M['losses']} L",fontsize=8.5,color=C['mut'])
save(fig,'donut.png')

# 13 slippage stress
fig,ax=plt.subplots(figsize=(6.2,2.6))
pts=[0,10,25,50]; net=[M['net'],1930.08,1901.96,1855.08]
ax.plot(pts,net,marker='o',color=C['teal'],lw=1.6)
for x,y in zip(pts,net): ax.annotate(f'${y:,.0f}',(x,y),xytext=(0,7),textcoords='offset points',ha='center',fontsize=7.5)
ax.set_xlabel('Extra slippage per trade (points)'); ax.set_ylabel('Net P/L')
ax.set_ylim(min(net)-120,max(net)+120)
ax.set_title('Slippage stress test',loc='left',fontsize=9.5,fontweight='bold')
save(fig,'slippage.png')

# 14 strategy cumulative lines
fig,ax=plt.subplots(figsize=(11,3.0))
palette={'S6':C['teal'],'S7':C['blue'],'S5':C['gold'],'S8':C['violet'],'S2':C['neg'],'S4':'#a16207'}
for s in ['S6','S7','S5','S8','S4','S2']:
    g=df[df.strategy==s]
    if len(g): ax.plot(g.close_time,g.net.cumsum(),lw=1.2,label=s,color=palette.get(s,C['mut']))
ax.axhline(0,color=C['ink'],lw=.8)
ax.legend(ncol=6,fontsize=7.5,frameon=False,loc='upper left')
ax.xaxis.set_major_formatter(mdates.DateFormatter('%b')); ax.set_ylabel('Cumulative P/L')
ax.set_title('Cumulative P/L per strategy',loc='left',fontsize=10,fontweight='bold')
save(fig,'strat_lines.png')
print("charts done")
