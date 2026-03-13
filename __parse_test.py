import json

lines = open('c:/Users/franc/Desktop/TileStories_App/__test_legend_session5.json').readlines()
events = [json.loads(l) for l in lines if l.strip() and l.strip().startswith('{')]
tests = {e['testID']: e for e in events if e.get('type') == 'testStart'}
errors = [e for e in events if e.get('type') == 'error']
fails = [e for e in events if e.get('type') == 'testDone' and e.get('result') == 'failure']
dones = [e for e in events if e.get('type') == 'testDone' and not e.get('hidden')]

print(f'Total done: {len(dones)}, failures: {len(fails)}, errors: {len(errors)}')
print('\nFAILED TESTS:')
for e in fails:
    tid = e['testID']
    name = tests.get(tid, {}).get('test', {}).get('name', '?')
    print(f'  [{tid}] {name}')

print('\nERROR EVENTS (message):')
for e in errors:
    tid = e.get('testID', '?')
    name = tests.get(tid, {}).get('test', {}).get('name', '?') if isinstance(tid, int) else '?'
    msg = e.get('error', '')[:200]
    print(f'  [{tid}] {name}: {msg}')
