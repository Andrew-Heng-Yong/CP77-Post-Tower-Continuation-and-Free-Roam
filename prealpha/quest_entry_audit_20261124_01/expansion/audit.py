"""Rebind the socket-aware reachability index to today's providers and inspect the entry actions."""
from collections import defaultdict, deque
import json
from pathlib import Path
import re

from sources import *

# Opening actions to verify on actual reachable input sockets. These are journal,
# message or phone surfaces, distinct from a condition which merely reads a journal.
OPENINGS = {
    'q305_postcontent': ('q305_12_haunted_weapon.questphase','root/4',[5,6,30]),
    'wst_ep1_09': (r'wst_ep1_09\wst_ep1_09.questphase','root',[1,96]),
    'sts_ep1_12_pickup': ('wst_ep1_02.questphase','root',[2,33]),
    'mq305_combat_zone_report': ('mq305_01_hook.questphase','root',[23,26]),
    'mq306_dumpster': ('mq306_01_intro.questphase','root/9',[7,52,68]),
    'q304_car_retrieval': ('q304_car_retrieval_messages.questphase','root',[0]),
    'q304_splinter_stash': ('q304_slider_stash.questphase','root',[15,17]),
    'wst_ep1_11_bill_meeting': ('wst_ep1_11.questphase','root',[59,76]),
    'wst_ep1_05': ('wst_ep1_05.questphase','root',[3,70]),
    'wst_ep1_04': ('wst_ep1_04.questphase','root',[6,29]),
    'sts_ep1_08_steven_meeting_night_city': ('steven_boot.questphase','root/100/501',[8,58]),
}

def walk(obj):
    if isinstance(obj,dict):
        yield obj
        for child in obj.values(): yield from walk(child)
    if isinstance(obj,list):
        for child in obj: yield from walk(child)

def main():
    q=db(REG/'registry_02/registry.sqlite3')
    r=db(REG/'routes_02/routes.sqlite3')
    source=read(WORK/'providers.json')
    by_depot=defaultdict(list)
    for v in source['members']: by_depot[v['depot']].append(v)
    save=read(HERE.parent/'save.json')
    xl=(G/(COMBINED+'.xl')).read_text(encoding='utf-8-sig')
    prior=read(MAN)
    assert digest(G/COMBINED)==prior['archive_sha256']
    assert digest(G/(COMBINED+'.xl'))==next(v['sha256'] for v in prior['core_files'] if v['path']==COMBINED+'.xl')
    def registration(path):
        pattern=r'(?m)^\s*- path: '+re.escape(path)+r'\s+parent: ep1\\quest\\ep1.quest\s+input:\s+node: \[1\]\s+socket: Out'
        assert len(re.findall(pattern,xl))==1,path

    def node(rid,graph,n):
        return json.loads(q.execute('select parameters_json from nodes where rid=? and graph=? and id=?',(rid,graph,n)).fetchone()[0])

    def chain(ordinal):
        reg=r.execute('select * from roots where ordinal=?',(ordinal,)).fetchone()
        registration(reg['depot'])
        reached={tuple(x) for x in r.execute('select rid,graph,node from reached where root=?',(ordinal,))}
        resources={}
        contexts=[]
        for rr in r.execute('select rid,graph,entry from contexts where root=? order by rid,graph,entry',(ordinal,)):
            rid=rr['rid']
            if rid not in resources:
                res=q.execute('select depot,role,sha256,archive from resources where rid=?',(rid,)).fetchone()
                rows=by_depot[res['depot']]
                assert len(rows)==1 and rows[0]['sha256']==res['sha256'] and Path(rows[0]['archive']).name==Path(res['archive']).name, (dict(res),rows)
                resources[rid]=res['depot']
            contexts.append([resources[rid],rr['graph'],rr['entry']])
        bounds=[json.loads(x[0]) for x in r.execute('select record_json from boundaries where root=?',(ordinal,))]
        return reg['depot'],reached,resources,contexts,bounds

    def witness(rid,graph,target,depot,contexts):
        names={entry for name,part,entry in contexts if name==depot and part==graph}
        starts=[v['id'] for v in q.execute('select id,parameters_json from nodes where graph=? and rid=? and type=?',
                                            (graph,rid,'questInputNodeDefinition'))
                if json.loads(v['parameters_json']).get('socketName',{}).get('$value') in names]
        adjacency=defaultdict(list)
        for e in q.execute('select source,source_socket,destination,destination_socket from edges where graph=? and rid=? order by source,destination',
                           (graph,rid)):
            adjacency[e[0]].append(tuple(e))
        queue=deque((i,[]) for i in starts)
        visited=set()
        while queue:
            cur,trail=queue.popleft()
            if cur in visited: continue
            visited.add(cur)
            if cur==target:
                tests=[]
                for n,output,_,_ in trail:
                    condition=node(rid,graph,n).get('condition')
                    if condition:
                        tests.append(dict(node=n,output=output,condition=condition))
                return dict(inputs=sorted(names),edges=trail,conditions=tests)
            queue.extend((e[2],trail+[e]) for e in adjacency[cur])
        raise AssertionError((rid,graph,target,names))

    entries=[]
    for id,ordinal in ROUTES.items():
        depot,reached,resources,contexts,bounds=chain(ordinal)
        suffix,graph,nodes=OPENINGS[id]
        rid,=[i for i,name in resources.items() if name.endswith(suffix)]
        writers=[]
        for n in nodes:
            assert (rid,graph,n) in reached,(id,n)
            params=node(rid,graph,n)
            assert params['$type'] in ('questJournalNodeDefinition','questPhoneManagerNodeDefinition'),params['$type']
            paths=[v['realPath'] for v in walk(params) if v.get('realPath')]
            assert paths
            sockets=sorted({e[1] for e in q.execute('select source,destination_socket from edges where rid=? and graph=? and destination=?',(rid,graph,n))
                            if (rid,graph,e[0]) in reached})
            if params['$type']=='questJournalNodeDefinition' and 'Active' not in sockets:
                continue
            name=resources[rid]
            donor_graph='root/3' if id=='sts_ep1_08_steven_meeting_night_city' else graph
            donor_filename='sts_ep1_08_cleanup.questphase' if id=='sts_ep1_08_steven_meeting_night_city' else Path(name).name
            donor_matches=[]
            for native in q.execute("select rid,depot,sha256 from resources where role='STOCK' and depot like ?",('%\\'+donor_filename,)):
                if not any(v['sha256']==native['sha256'] for v in by_depot.get(native['depot'],[])): continue
                raw=q.execute('select parameters_json from nodes where rid=? and graph=? and id=?',(native['rid'],donor_graph,n)).fetchone()
                if raw and json.loads(raw[0])==params:
                    donor_matches.append(dict(depot=native['depot'],graph=donor_graph,node=n,sha256=native['sha256']))
            assert donor_matches,(id,n)
            writers.append(dict(depot=name,graph=graph,node=n,kind=params['type']['$type'],sockets=sockets,paths=paths,
                                matching_stock_actions=donor_matches,local_witness=witness(rid,graph,n,name,contexts)))
        assert writers,id
        wrid,=[i for i,v in resources.items() if v==depot]
        tags=sorted({v['factName'] for rid,graph,n in reached if rid==wrid and graph=='root'
                     for v in walk(node(rid,graph,n)) if str(v.get('factName','')).startswith('PTFR') and
                     str(v.get('factName','')).endswith(('_Issued','_Entered','_Fault','_Claimed'))})
        qrow=q.execute('select title from quests where id=?',(id,)).fetchone()
        rec=next(x for x in save['roots'] if x['id']==id)
        entries.append(dict(id=id,title=qrow[0],depot=depot,structurally_reached_nodes=len(reached),
                            current_socket_contexts=contexts,referenced_graph_resource_count=len(resources),boundaries=bounds,
                            visible_action_examples=writers,saved_root_states=rec['serialized_states'],
                            serialized_receipts={k:save['facts'][k] for k in tags if save['facts'].get(k) is not None}))
        if id in PARENT_GIGS:
            parent_ordinal,expected=PARENT_GIGS[id]
            parent,reachable,ref,_,_=chain(parent_ordinal)
            setters=defaultdict(list)
            for i,name in ref.items():
                for fact in expected:
                    for rw in q.execute("select graph,id,parameters_json from nodes where rid=? and parameters_json like ?",(i,'%'+fact+'%')):
                        if (i,rw['graph'],rw['id']) not in reachable: continue
                        for arg in walk(json.loads(rw['parameters_json'])):
                            if arg.get('$type')=='questSetVar_NodeType' and arg.get('factName')==fact and arg.get('value',0)>0:
                                setters[fact].append([name,rw['graph'],rw['id'],arg['value']])
            entries[-1]['prerequisite_gig']=dict(depot=parent,direct_positive_setters=setters,
                                                 without_direct_setter=sorted(set(expected)-set(setters)))
        if id=='sts_ep1_08_steven_meeting_night_city':
            alt,reach,refs,_,ab=chain(569)
            sites=[]
            for i,path in refs.items():
                for rw in q.execute("select graph,id,parameters_json from nodes where rid=? and type='questPhoneManagerNodeDefinition'",(i,)):
                    if (i,rw['graph'],rw['id']) in reach and 'biomonitor_destroyed_meeting_invitation' in rw['parameters_json']:
                        sites.append([path,rw['graph'],rw['id']])
            assert sites
            entries[-1]['restored_predecessor_path']=dict(depot=alt,invitation_actions=sites,boundaries=ab,
                                                         current_graph_resources=len(refs))
    # Compare the source-matched native information branch against the entire
    # logical expression at each private preflight, not a string on a disconnected node.
    wr,reach,refs,_,_=chain(144)
    w,=[i for i,v in refs.items() if v==wr]
    stock,=[i for i,v in refs.items() if v.endswith('q304_slider_stash.questphase')]
    condition=lambda i,n: node(i,'root',n)['condition']
    for n in [2,3,90]:
        x=condition(w,n)
        assert x['operation']=='AND' and condition(stock,2) in x['conditions']
        assert any(v.get('operation')=='NOR' and v['conditions']==[condition(stock,3)] for v in x['conditions'])
    def edges(rid,graph):
        return {tuple(row) for row in q.execute('select source,source_socket,destination,destination_socket from edges where rid=? and graph=?',(rid,graph))}
    assert {(0,'Out',14,'In'),(14,'Out',15,'Active'),(15,'Out',17,'Active'),(0,'Out',2,'In')} <= edges(stock,'root')
    assert {(3,'True',4,'In'),(4,'Out',89,'In'),(89,'Out',90,'In'),(90,'False',91,'In')} <= edges(w,'root')
    assert not any(e[0]==91 for e in edges(w,'root'))
    vt=dict(stock_resource=refs[stock],native_information_pause=condition(stock,14),native_edges=sorted(edges(stock,'root')),
            wrapper=wr,required_at_nodes=[2,3,90],loaded=condition(stock,2),must_be_false=condition(stock,3),
            irreversible_receipt_within_graph=node(w,'root',4)['type'],late_fault=node(w,'root',91)['type'])
    mh=next(v for v in entries if v['id']=='q304_car_retrieval')
    assert (115,'Out1',2,'In1') in edges(12821,'root') and node(13418,'root',9)['socketName']['$value']=='In1'
    assert (9,'Out',0,'Active') in edges(13418,'root') and not edges(12821,'root/2')
    assert node(12821,'root',2)['phaseResource']['DepotPath']['$value']==q.execute('select depot from resources where rid=13418').fetchone()[0]
    mh['boundary_review']='Root 115.Out1 enters phase node 2.In1. The empty inline graph was indexed alongside its authored external messages phase, where 9.In1 leads to 0.Active. CutDestination is a separate socket. The first message is reachable.'
    shot=next(v for v in entries if v['id']=='mq305_combat_zone_report')
    assert len(shot['boundaries'])==4 and all(b['entry']=='Prefetch' for b in shot['boundaries'])
    shot['boundary_review']='Four downstream Prefetch sockets concern the apartment, bunker, lab and outcome scenes. The opening Hands briefing has its own reachable action. Scene loading remains an engine observation.'
    supplements=[]
    for key,dirname in SUPPLEMENTS.items():
        folder=PROJ/dirname
        depot=rf'towercontinued\{DIRS[key]}\entry.questphase'
        registration(depot)
        origins=read(folder/'work/sources_01/providers.json')
        donors=[x for x in origins['hits'] if x['depot'] in by_depot]
        for donor in donors:
            assert any(v['sha256']==donor['sha256'] for v in by_depot[donor['depot']]),donor['depot']
        # The installed NCART candidate inherited the final tour with the dialogue edit.
        reference=PROJ/'ncart_post_tower_20261118_01/work/pack_01/source'
        payload={}
        for file in (SOURCES/'towercontinued'/DIRS[key]).rglob('*'):
            if file.suffix not in ('.questphase','.scene'): continue
            rel=str(file.relative_to(SOURCES));hashed=digest(file)
            assert digest(reference/rel)==hashed and len(by_depot[rel])==1 and by_depot[rel][0]['sha256']==hashed
            payload[rel]=hashed
        supplements.append(dict(id=key,kind='tour job' if key=='mq061' else 'metro service',depot=depot,
                                rebound_native_sources=len(donors),private_phases_scenes=payload,
                                previous_verification=str((folder/'candidate_01/verification.json').relative_to(ROOT))))
    out=dict(scope='Eleven selected EP1 jobs, extra tour job and metro service',
             archive_sha256=prior['archive_sha256'],xl_sha256=digest(G/(COMBINED+'.xl')),
             archive_count=source['archives'],save_sha256=save['sha256'],entries=entries,supplemental=supplements,
             voodoo_order_difference=vt,rootless_query_controls=sorted(set(read(WORK/'requested.json'))-set(by_depot)),
             source_providers=source['members'])
    (HERE/'entries.json').write_text(json.dumps(out,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    print(len(entries),'entries and',len(supplements),'supplements,',sum(len(x['visible_action_examples']) for x in entries),'socket-reachable opening actions')

if __name__=='__main__':
    main()
