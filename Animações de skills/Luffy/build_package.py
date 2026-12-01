"""Package Roblox files using the user supplied MP3, trimmed to 00:00-00:04."""
from pathlib import Path
import subprocess, wave, xml.etree.ElementTree as ET, json, hashlib
ROOT=Path(__file__).resolve().parent
subprocess.run(['ffmpeg','-y','-v','error','-i',str(ROOT/'audio/GATLING-FONTE-USUARIO.mp3'),'-t','4','-ar','44100','-ac','1','-c:a','pcm_s16le',str(ROOT/'audio/GATLING-4s-ORIGINAL.wav')],check=True)
rbx=ET.Element('roblox',{'version':'4'})
ET.SubElement(rbx,'External').text='null'
ET.SubElement(rbx,'External').text='nil'
def script(parent,cls,name,source):
    item=ET.SubElement(parent,'Item',{'class':cls,'referent':'RBX'+name})
    props=ET.SubElement(item,'Properties')
    ET.SubElement(props,'string',{'name':'Name'}).text=name
    ET.SubElement(props,'ProtectedString',{'name':'Source'}).text=source
    return item
module=script(rbx,'ModuleScript','Gatling',(ROOT/'Gatling.luau').read_text(encoding='utf-8'))
ET.indent(rbx)
ET.ElementTree(rbx).write(ROOT/'Gatling.rbxmx',encoding='utf-8',xml_declaration=True)
# Standalone preview place: minimal floor, spawn, module, demo; never edits the user's game.
place=ET.Element('roblox',{'version':'4'})
def item(parent,cls,name):
    e=ET.SubElement(parent,'Item',{'class':cls,'referent':'RBX'+name})
    p=ET.SubElement(e,'Properties');ET.SubElement(p,'string',{'name':'Name'}).text=name
    return e,p
workspace,_=item(place,'Workspace','Workspace')
floor,p=item(workspace,'Part','Baseplate')
ET.SubElement(p,'bool',{'name':'Anchored'}).text='true'
v=ET.SubElement(p,'Vector3',{'name':'size'})
for k,n in zip('XYZ',(100,1,100)): ET.SubElement(v,k).text=str(n)
cf=ET.SubElement(p,'CoordinateFrame',{'name':'CFrame'})
for k,n in zip(['X','Y','Z','R00','R01','R02','R10','R11','R12','R20','R21','R22'],[0,-.5,0,1,0,0,0,1,0,0,0,1]): ET.SubElement(cf,k).text=str(n)
spawn,p=item(workspace,'SpawnLocation','SpawnLocation')
ET.SubElement(p,'bool',{'name':'Anchored'}).text='true'
v=ET.SubElement(p,'Vector3',{'name':'size'})
for k,n in zip('XYZ',(6,1,6)): ET.SubElement(v,k).text=str(n)
rep,_=item(place,'ReplicatedStorage','ReplicatedStorage')
script(rep,'ModuleScript','Gatling',(ROOT/'Gatling.luau').read_text(encoding='utf-8'))
starter,_=item(place,'StarterPlayer','StarterPlayer')
scripts,_=item(starter,'StarterPlayerScripts','StarterPlayerScripts')
script(scripts,'LocalScript','GatlingDemo',(ROOT/'Demo.client.luau').read_text(encoding='utf-8'))
ET.indent(place)
ET.ElementTree(place).write(ROOT/'Gatling-DEMO.rbxlx',encoding='utf-8',xml_declaration=True)
manifest={}
for p in ROOT.rglob('*'):
    if p.is_file() and p.name!='manifest.json':
        manifest[p.relative_to(ROOT).as_posix()]={'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
(ROOT/'manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
print('Audio: user MP3 trimmed 00:00-00:04; no synthetic audio')
print('Roblox XML parsed:',ET.parse(ROOT/'Gatling.rbxmx').getroot().tag,ET.parse(ROOT/'Gatling-DEMO.rbxlx').getroot().tag)
