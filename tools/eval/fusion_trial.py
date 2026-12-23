"""Offline trial: can the P(study) weights be learned? Leave-one-ISO-week-out.

Usage: python3 tools/eval/fusion_trial.py <run.json>   (needs numpy, scipy,
scikit-learn). `hand` mirrors lib/features/ingestion/pipeline_config.dart and
studyLogit in fusion.dart; the "formula check" line shows they still agree.
"""
import csv, json, math, sys, datetime as dt
from pathlib import Path
import numpy as np
from collections import Counter
from scipy.optimize import minimize
R=str(Path(__file__).resolve().parents[2])+'/'
lab={r['file'].split('__')[0]:r for r in csv.DictReader(open(R+'test/fixtures/photos/labels.csv'))}
ph=json.load(open(sys.argv[1]))['photos']
cap=lambda v:max(0,min(1,v))
names=['b0','scene','personal','ocr','text','kw','specific','code','slot','presence','absent','selfie','chat','meme','social','registration','foreign','blur','dark']
hand=np.array([-2,2.5,2.5,1.5,2,1,1.5,3,2,.8,1,2,2,3,2,10,1.5,1,2],float)
sign=np.array([1,1,-1,1,1,1,1,1,1,1,-1,-1,-1,-1,-1,-1,-1,-1,-1],float)
def terms(f):
    pt=f['personal_term_on']; ne=not f['academic_evidence'] and f['user_code_hits']==0 and not f['class_id_hit']
    return [1,f['scene_academic'],f['scene_personal'] if pt else 0,
      math.log(1+f['ocr_chars'])/math.log(401) if f['ocr_term_on'] else 0,cap(f['text_match']/1.5),
      (1 if f['camera'] else .3)*cap(f['academic_kw_hits']/3),cap(f['specific_title_hits']),cap(f['user_code_hits']+f['class_id_hit']),
      f['tau']*f['in_slot'] if f['slot_term_on'] else 0,f['cluster_confirmed'],f['day_likely_absent'],
      cap((f['face_ratio'] if pt else f['selfie'])/.08),f['chat_cue'] and ne,f['meme_cue'],f['social_cue'] and ne,
      f['registration_cue'],f['foreign_code_hits']>0 and f['user_code_hits']==0,f['blur_low'],f['dark']]
rows=[p for p in ph if p['bucket']!='excluded' and p['evidence'].get('features')]
X=np.array([terms(p['evidence']['features']) for p in rows],float)*sign
y=np.array([lab[p['asset_id']]['is_study']=='1' for p in rows],float)
wk=np.array(['%d-W%02d'%dt.date.fromisoformat(p['taken_at'][:10]).isocalendar()[:2] for p in rows])
sig=lambda z:1/(1+np.exp(-np.clip(z,-35,35)))
stored=np.array([p['evidence']['pStudy'] for p in rows])
print('rows',len(y),'study',int(y.sum()),'| formula check, max |mine-app|: %.4f'%np.abs(sig(X@hand)-stored).max())
print('study per week',dict(Counter(wk[y==1])),'| weeks',len(set(wk)))
print('terms never active in any study photo:',[n for i,n in enumerate(names) if not X[y==1][:,i].any()])
print('terms active in <5 photos at all:',[n for i,n in enumerate(names) if (X[:,i]!=0).sum()<5])
def fit(X,y,lam,centre):
    def L(w):
        z=X@w; p=sig(z); return np.logaddexp(0,z).sum()-y@z+lam/2*((w-centre)**2).sum(), X.T@(p-y)+lam*(w-centre)
    return minimize(L,centre.copy(),jac=True,method='L-BFGS-B',bounds=[(None,None)]+[(0,None)]*(X.shape[1]-1)).x
def report(n,p):
    q=np.clip(p,1e-6,1-1e-6)
    print(f"{n:34} logloss {-(y*np.log(q)+(1-y)*np.log(1-q)).mean():.3f} | study kept {int((p[y==1]>=.35).sum())}/{int(y.sum())}, >=.85 {int((p[y==1]>=.85).sum())} | not-study kept {int((p[y==0]>=.35).sum())}, >=.85 {int((p[y==0]>=.85).sum())}")
report('hand weights',sig(X@hand))
zero=np.zeros(len(hand))
for nm,c in (('from scratch',zero),('starting from hand weights',hand)):
    for lam in (.1,1,10):
        p=np.zeros(len(y))
        for w in set(wk):
            te=wk==w; p[te]=sig(X[te]@fit(X[~te],y[~te],lam,c))
        report(f'{nm}, reg {lam}',p)
# stability: how far weights move when one week is left out (reg 1)
W=np.array([fit(X[wk!=w],y[wk!=w],1,hand) for w in sorted(set(wk[y==1]))])
print('weight range across held-out study weeks (reg 1, from hand):')
print({n:(round(W[:,i].min(),2),round(W[:,i].max(),2),float(hand[i])) for i,n in enumerate(names) if np.ptp(W[:,i])>.3 or abs(W[:,i].mean()-hand[i])>.7})
print('\n--- ranking (no cut-off) ---')
from sklearn.metrics import roc_auc_score
def rank(n,p):
    s=np.sort(p[y==1])[::-1]
    print(f"{n:34} AUC {roc_auc_score(y,p):.3f} | not-study kept to keep 9/10 study: {int((p[y==0]>=s[8]).sum())}, 7/10: {int((p[y==0]>=s[6]).sum())}")
rank('hand weights',sig(X@hand))
for nm,c in (('from scratch',zero),('starting from hand weights',hand)):
    for lam in (.1,1,10):
        p=np.zeros(len(y))
        for w in set(wk):
            te=wk==w; p[te]=sig(X[te]@fit(X[~te],y[~te],lam,c))
        rank(f'{nm}, reg {lam}',p)
print('\n--- not-study with hand P(study) >= .85 ---')
hi=[i for i in range(len(y)) if y[i]==0 and stored[i]>=.85]
F=lambda i:rows[i]['evidence']['features']
print(len(hi),'type',Counter(lab[rows[i]['asset_id']]['type'] for i in hi),'source',Counter(rows[i]['source'] for i in hi),'bucket',Counter(rows[i]['bucket'] for i in hi))
print('scene top',Counter(F(i)['clip_top'] for i in hi).most_common(8))
print('mean push per term (logit):',{n:round(float((X[hi][:,i]*hand[i]).mean()),2) for i,n in enumerate(names) if abs((X[hi][:,i]*hand[i]).mean())>.05})
print('mean push, study photos    :',{n:round(float((X[y==1][:,i]*hand[i]).mean()),2) for i,n in enumerate(names) if abs((X[y==1][:,i]*hand[i]).mean())>.05})
inbox=[i for i in range(len(y)) if y[i]==0 and rows[i]['bucket'].startswith('review')]
print('not-study in review:',len(inbox),Counter((lab[rows[i]['asset_id']]['type'],F(i)['clip_top']) for i in inbox).most_common(12))
print('  with clip_other>=.9:',sum(F(i)['clip_other']>=.9 for i in inbox),' clip_screen>=.5:',sum((F(i)['clip_screen'] or 0)>=.5 for i in inbox))
print('study with clip_other>=.9:',[(rows[i]['asset_id'],rows[i]['bucket']) for i in range(len(y)) if y[i]==1 and F(i)['clip_other']>=.9])
