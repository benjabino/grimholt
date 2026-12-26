"""critic_sheets.py SHOTS REVIEW OUT: joins the recorded pictures into the numbered sheets the brief names. A missing picture is left black and named."""
import sys,os,glob,shutil,subprocess
from PIL import Image
S,R,O=sys.argv[1:4]; W,H=1000,461; lost=[]
def find(k):
    if os.path.isabs(k): return k
    for p in (f'{S}/{k}.png',f'/tmp/shots/{k}.png'):
        if os.path.exists(p): return p
    g=sorted(glob.glob(f'{S}/{k}*.png')); return g[len(g)//2] if g else None
def sheet(name,L):
    s=Image.new('RGB',(2*W,(len(L)+1)//2*H))
    for i,k in enumerate(L):
        f=find(k)
        if f and os.path.exists(f): s.paste(Image.open(f).convert('RGB').resize((W,H),1),(i%2*W,i//2*H))
        else: lost.append(f'{name}: {k}')
    s.save(f'{R}/{name}.png')
def frame(c,t):
    f=f'{O}/_{c}_{t}.png'; subprocess.call(['ffmpeg','-v','error','-y','-ss',str(t),'-i',f'{O}/clip_{c}.avi','-frames:v','1',f]); return f
sheet('1_menus',['warrior_title0','warrior_create','warrior_ui_bag','warrior_ui_stash','warrior_ui_shop','pages_page_filter'])
sheet('2_menus',['warrior_ui_map','warrior_ui_tasks','warrior_ui_gamble','warrior_ui_filter','warrior_ui_party','warrior_hub0'])
sheet('3_moor_wood',['warrior_fight0_03','warrior_fight0_08','warrior_fight0_12','rogue_fight1_03','rogue_fight1_07','rogue_fight1_12'])
sheet('4_ice_fire',['sorcerer_fight2_03','sorcerer_fight2_08','sorcerer_fight2_12','archer_fight3_03','archer_fight3_07','archer_fight3_12'])
sheet('5_dungeons_bosses',['warrior_boss0_3','rogue_boss1_4','sorcerer_boss2_4','archer_boss3_4','warrior_dun0_b2','archer_dun3_b2'])
sheet('6_new_systems',['work_work','pq_tasks','pq_party','pq_chat','rune_gb_table','rune_gb_bonds'])
sheet('7_gear_and_attacks',['dress_dress0','dress_dress_gods','dress_dress_bag','wild_w3_23','wild_w5_24','wild_w6_22'])
sheet('8_new',['deal_table','deal_party','shelf_ck_buy','shelf_ck_find','taste_taste_hud','taste_taste_pour','taste_board0','taste_board2','lord_lord0_knee','lord_lord2_knee'])
sheet('9_halls',['hall_hall01','hall_hall11','hall_hall21','hall_hall32','hall_hall31',frame('n6',4.5),frame('n6',9.5),frame('n7',5.0)])
sheet('10_ability_web',['ash_ash_0','ash_ash_1','ash_ash_2','ash_ash_far','ash_ash_mid','ash_ash_m4','ash_ash_cross','ash_ash_o'])
sheet('11_party_voice',['pq_talk0','pq_talk1','pq_voice','pages_page_tasks'])
for k,n in (('warrior_fight0_08','moor'),('archer_boss3_4','lastboss'),('warrior_ui_bag','bag'),('sorcerer_fight2_08','ice'),('ash_ash_2','tree')):
    f=find(k)
    if f: shutil.copy(f,f'{R}/full_{n}.png')
    else: lost.append(f'full_{n}: {k}')
print('missing:',lost or 'none')
