# Builds QTI 2.1 packages of the final quiz for itslearning.
# Run from the project folder: python3 _itslearning/make_qti.py final-quiz.qmd
import re, html, zipfile, sys, os
src = open(sys.argv[1] if len(sys.argv) > 1 else 'final-quiz.qmd').read()
def fmt(t):
    t = t.replace('\\\\$','$').replace('\\"','"')
    t = re.sub(r'\\u([0-9a-fA-F]{4})', lambda m: chr(int(m.group(1), 16)), t)
    parts = t.split('`')
    out = []
    for i,p in enumerate(parts):
        p = html.escape(p, quote=False)
        out.append(f'<code>{p}</code>' if i%2 else p)
    return ''.join(out)
blocks = re.findall(r'\*\*(\d+)\.\*\* (.*?)\n\n```\{r\}.*?c\(\n(.*?)\n\)\)\)', src, re.S)
why = re.findall(r'^(\d+)\. (.*)$', src.split('Answers explained')[1], re.M)
assert len(blocks)==10 and len(why)==10, (len(blocks), len(why))
items=[]
for (n,q,opts),(wn,w) in zip(blocks,why):
    choices=[]; correct=None
    for k,line in enumerate([l for l in opts.split('\n') if l.strip()]):
        m = re.match(r'\s*(answer = )?"(.*)",?$', line.strip())
        assert m, line
        cid = f'C{k+1}'
        if m.group(1): correct = cid
        # itslearning drops text between <code> spans in answer options, so options are plain text
        choices.append((cid, fmt(m.group(2).replace('`', ''))))
    assert correct
    items.append((int(n), fmt(q), choices, correct, fmt(w)))
def item_xml(n,q,choices,correct,why,feedback=True):
    ch = '\n'.join(f'        <simpleChoice identifier="{c}">{t}</simpleChoice>' for c,t in choices)
    fb_decl = '  <outcomeDeclaration identifier="FEEDBACK" cardinality="single" baseType="identifier"/>\n' if feedback else ''
    rp = ('''  <responseProcessing>
    <responseCondition>
      <responseIf>
        <match><variable identifier="RESPONSE"/><correct identifier="RESPONSE"/></match>
        <setOutcomeValue identifier="SCORE"><baseValue baseType="float">1</baseValue></setOutcomeValue>
      </responseIf>
      <responseElse>
        <setOutcomeValue identifier="SCORE"><baseValue baseType="float">0</baseValue></setOutcomeValue>
      </responseElse>
    </responseCondition>
    <setOutcomeValue identifier="FEEDBACK"><baseValue baseType="identifier">WHY</baseValue></setOutcomeValue>
  </responseProcessing>
  <modalFeedback outcomeIdentifier="FEEDBACK" showHide="show" identifier="WHY">''' + why + '''</modalFeedback>''') if feedback else \
    '  <responseProcessing template="http://www.imsglobal.org/question/qti_v2p1/rptemplates/match_correct"/>'
    return f'''<?xml version="1.0" encoding="UTF-8"?>
<assessmentItem xmlns="http://www.imsglobal.org/xsd/imsqti_v2p1" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:schemaLocation="http://www.imsglobal.org/xsd/imsqti_v2p1 http://www.imsglobal.org/xsd/qti/qtiv2p1/imsqti_v2p1.xsd" identifier="RE_final_q{n:02d}" title="R Essentials final quiz {n}" adaptive="false" timeDependent="false">
  <responseDeclaration identifier="RESPONSE" cardinality="single" baseType="identifier">
    <correctResponse><value>{correct}</value></correctResponse>
  </responseDeclaration>
  <outcomeDeclaration identifier="SCORE" cardinality="single" baseType="float"><defaultValue><value>0</value></defaultValue></outcomeDeclaration>
{fb_decl}  <itemBody>
    <p>{q}</p>
    <choiceInteraction responseIdentifier="RESPONSE" shuffle="false" maxChoices="1">
{ch}
    </choiceInteraction>
  </itemBody>
{rp}
</assessmentItem>
'''
def manifest(files):
    res='\n'.join(f'''    <resource identifier="RES_{os.path.splitext(f)[0]}" type="imsqti_item_xmlv2p1" href="{f}">
      <file href="{f}"/>
    </resource>''' for f in files)
    return f'''<?xml version="1.0" encoding="UTF-8"?>
<manifest xmlns="http://www.imsglobal.org/xsd/imscp_v1p1" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" identifier="MANIFEST_R_ESSENTIALS_FINAL_QUIZ" xsi:schemaLocation="http://www.imsglobal.org/xsd/imscp_v1p1 http://www.imsglobal.org/xsd/qti/qtiv2p1/qtiv2p1_imscpv1p2_v1p0.xsd">
  <organizations/>
  <resources>
{res}
  </resources>
</manifest>
'''
for name,fb in [('R_Essentials_final_quiz_QTI21.zip',True),('R_Essentials_final_quiz_QTI21_no_feedback.zip',False)]:
    files=[]
    with zipfile.ZipFile(os.path.join(os.path.dirname(os.path.abspath(__file__)), name),'w',zipfile.ZIP_DEFLATED) as z:
        for it in items:
            f=f'q{it[0]:02d}.xml'; files.append(f)
            z.writestr(f, item_xml(*it, feedback=fb))
        z.writestr('imsmanifest.xml', manifest(files))
    print(name, len(files))
