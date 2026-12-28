r"""Run from repo root: .\.venv\Scripts\python.exe .\cloud\test_public_demo.py
No real DB or credentials needed. Uses a fake read-only connection for route tests.
"""
import re
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'application'))
import app as app_module

HOST = 'https://localhost'

class FakeCursor:
    def execute(self, sql, params=()):
        query = ' '.join(sql.split()).lower()
        assert query.startswith('select'), 'Public demo attempted a database write'
        self.results = []
        if 'where u.email=%s and r.role_name=%s' in query:
            self.results = [dict(user_id=1, full_name='Demo User', email=params[0], department_id=1,
                                 role_name=params[1], department_name='Demo Department')]
        elif 'select ticket_id from tickets limit 1' in query:
            self.results = [dict(ticket_id=1)]
        elif 'select count(*) as total' in query:
            self.results = [dict(total=0, unresolved=0, completed=0, avg_hours=None)]
    def fetchall(self):
        return self.results
    def close(self):
        pass

class FakeDB:
    def cursor(self, dictionary=False):
        return FakeCursor()
    def close(self):
        pass

class PublicDemoTests(unittest.TestCase):
    def setUp(self):
        self.config = patch.object(app_module, 'load_config', return_value={
            'APP_MODE':'public_demo', 'SECRET_KEY':'test-only-not-deployment-'*3})
        self.db = patch.object(app_module, 'connect', return_value=FakeDB())
        self.config.start(); self.db.start()
        self.addCleanup(self.config.stop); self.addCleanup(self.db.stop)
        self.app = app_module.create_app()
        self.app.testing = True
        self.client = self.app.test_client()

    def csrf(self):
        page = self.client.get('/login', base_url=HOST)
        self.assertEqual(page.status_code, 200)
        self.assertNotIn(b'name="password"', page.data)
        return re.search(rb'name="csrf_token" value="([^"]+)"', page.data).group(1).decode()

    def post(self, url, data=None):
        data = dict(data or {}, csrf_token=self.csrf())
        return self.client.post(url, data=data, base_url=HOST, headers={'Referer':HOST+'/login'})

    def enter(self, role):
        result = self.post('/demo/enter', {'role':role})
        self.assertEqual(result.status_code, 302)
        self.assertIn('Secure', result.headers.get('Set-Cookie',''))

    def test_role_selection(self):
        for role in app_module.DEMO_ROLES:
            self.enter(role)
            result = self.client.get('/dashboard', base_url=HOST)
            self.assertEqual(result.status_code, 200)
            self.assertIn(role.encode(), result.data)

    def test_invalid_selection_and_csrf(self):
        self.assertEqual(self.post('/demo/enter', {'role':'Other'}).status_code, 400)
        self.assertEqual(self.client.post('/demo/enter', data={'role':'Requester'}, base_url=HOST).status_code, 400)

    def test_mutations_blocked(self):
        self.enter('System Administrator')
        for path in ['/tickets/new','/assets/new','/assets/1/edit','/users/new','/users/1/edit']:
            self.assertEqual(self.client.get(path, base_url=HOST).status_code, 403, path)
            self.assertEqual(self.post(path).status_code, 403, path)
        self.assertEqual(self.post('/tickets/1/workflow').status_code, 403)
        self.assertEqual(self.post('/login').status_code, 403)

    def test_role_permissions_and_export(self):
        self.enter('Requester')
        for path in ['/assets','/users','/reports']:
            self.assertEqual(self.client.get(path, base_url=HOST).status_code, 403, path)
        self.assertEqual(self.post('/reports/export').status_code, 403)
        self.enter('Church Management')
        self.assertEqual(self.client.get('/tickets/1', base_url=HOST).status_code, 403)
        self.assertEqual(self.client.get('/users', base_url=HOST).status_code, 403)
        response = self.post('/reports/export')
        self.assertEqual(response.status_code, 200)
        self.assertIn(b'support_department', response.data)

    def test_logout_and_health(self):
        self.assertEqual(self.client.get('/health', base_url=HOST).status_code, 200)
        self.enter('Requester')
        self.assertEqual(self.post('/logout').status_code, 302)
        self.assertEqual(self.client.get('/dashboard', base_url=HOST).status_code, 302)

    def test_local_mode_uses_normal_login(self):
        with patch.object(app_module, 'load_config', return_value={'APP_MODE':'local','SECRET_KEY':'test-only'}):
            local = app_module.create_app().test_client()
            self.assertIn(b'name="password"', local.get('/login').data)
            self.assertNotIn(b'Explore dashboard', local.get('/login').data)

if __name__ == '__main__':
    unittest.main(verbosity=2)
