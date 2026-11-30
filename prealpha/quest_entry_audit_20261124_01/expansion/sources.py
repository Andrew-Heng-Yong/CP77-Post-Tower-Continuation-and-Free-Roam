"""Collect the exact graph inventory for the eleven EP1 job starts and two later additions."""
import hashlib
import json
from pathlib import Path
import sqlite3

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
PROJ = ROOT / 'prealpha'
REG = PROJ / 'quest_resume_registry_20261112_01'
WORK = HERE / 'work'
MAN = PROJ / 'kerry_front_door_20261124_01/installed_manifest.json'
COMBINED = r'archive/pc/mod/zzzz_PTFR_Combined.archive'
SOURCES = Path(json.loads(MAN.read_text())['archive_source'])
G = Path(json.loads(MAN.read_text())['game_root'])
ROUTES = {
    'q305_postcontent':98, 'wst_ep1_09':99, 'sts_ep1_12_pickup':100,
    'mq305_combat_zone_report':121, 'mq306_dumpster':122, 'q304_car_retrieval':123,
    'q304_splinter_stash':144, 'wst_ep1_11_bill_meeting':145, 'wst_ep1_05':146,
    'wst_ep1_04':147, 'sts_ep1_08_steven_meeting_night_city':148,
}
SUPPLEMENTS = {'mq061':'welcome_to_paradise_20261118_01','ncart':'ncart_post_tower_20261118_01'}
DIRS = {'mq061':'paradise','ncart':'ncart'}
PARENT_GIGS = {
    'wst_ep1_05':(559,['sts_ep1_04_blueprints_corpo','sts_ep1_04_mr_hands_holo_convinced','hasan_default_on']),
    'wst_ep1_04':(560,['sts_ep1_03_dogtag_obtained']),
    'sts_ep1_12_pickup':(567,['wst_ep1_02_active']),
    'wst_ep1_11_bill_meeting':(568,['sts_ep1_10_finished','sts_ep1_10_dodger_dead']),
    'sts_ep1_08_steven_meeting_night_city':(569,['sts_ep1_08_finished']),
    'wst_ep1_09':(570,['wst_ep1_09_active']),
}

def read(p):
    return json.loads(p.read_text(encoding='utf-8-sig'))

def digest(p):
    with p.open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest().upper()

def db(path):
    con = sqlite3.connect(path.resolve().as_uri()+'?mode=ro',uri=True)
    con.row_factory=sqlite3.Row
    return con

def sources():
    r = db(REG / 'routes_02/routes.sqlite3')
    q = db(REG / 'registry_02/registry.sqlite3')
    queries=set()
    for ordinal in [*ROUTES.values(),*(k for k,_ in PARENT_GIGS.values())]:
        rids = [x[0] for x in r.execute('select distinct rid from contexts where root=?',(ordinal,))]
        queries.update(q.execute('select depot from resources where rid=?',(rid,)).fetchone()[0] for rid in rids)
    for key,dirname in SUPPLEMENTS.items():
        queries.update(p for p in read(PROJ/dirname/'queries.json') if p.endswith(('.quest','.scene','.questphase')))
        queries.update(str(p.relative_to(SOURCES)) for p in (SOURCES/'towercontinued'/DIRS[key]).rglob('*')
                       if p.suffix in ('.questphase','.scene'))
    queries.update([r'ep1\openworld\world_stories\ep1_world_stories.questphase',
                    r'ep1\quest\ep1_default_dialogs.questphase',
                    r'ep1\quest\ep1_persistent_content.questphase',r'ep1\quest\minor_quests\ep1_minor_quests.questphase',
                    r'ep1\openworld\street_stories\sts_ep1_08\phases\sts_ep1_08_cleanup.questphase'])
    for owner in read(PROJ/'sidejobs_s29/prepared_04/prepared.json')['jobs']:
        if owner['id'] in ROUTES:
            queries.add(owner['native'])
    for owner in read(PROJ/'sidejobs_s24/ep1/contract02.json')['owners']:
        queries.add(owner['native_main'])
    for depot in list(queries):
        if depot.startswith(('towercontinued\\johnny_batch','towercontinued\\sidejobs_s29\\native')):
            queries.update(x[0] for x in q.execute("select depot from resources where role='STOCK' and depot like ?",
                                                  ('%\\'+Path(depot).name,)))
    WORK.mkdir(exist_ok=True)
    (WORK/'requested.json').write_text(json.dumps(sorted(queries),indent=2))
    print(len(queries),'resource paths')

if __name__ == '__main__':
    sources()
