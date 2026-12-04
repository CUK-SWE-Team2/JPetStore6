#
#    Copyright 2010-2026 the original author or authors.
#
#    Licensed under the Apache License, Version 2.0 (the "License");
#    you may not use this file except in compliance with the License.
#    You may obtain a copy of the License at
#
#       https://www.apache.org/licenses/LICENSE-2.0
#
#    Unless required by applicable law or agreed to in writing, software
#    distributed under the License is distributed on an "AS IS" BASIS,
#    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#    See the License for the specific language governing permissions and
#    limitations under the License.
#

"""Exercise the deployed demo over trusted HTTPS; credentials stay in a private file."""
import base64
import datetime
import html
from html.parser import HTMLParser
import http.cookiejar
import json
from pathlib import Path
import re
import socket
import ssl
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

ROOT = Path(__file__).resolve().parent.parent
PRIVATE = ROOT / '.deployment-private'
ACCESS = json.loads((PRIVATE / 'access.json').read_text(encoding='utf-8'))
BASE = ACCESS['url'].rstrip('/')
HOST = urllib.parse.urlparse(BASE).hostname
REPORT = ROOT / 'deploy' / 'verification.json'
RESULTS = json.loads(REPORT.read_text(encoding='utf-8')) if REPORT.exists() else {}


def record(name, evidence):
    RESULTS[name] = {'passed': True, 'utc': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'evidence': evidence}
    REPORT.write_text(json.dumps(RESULTS, ensure_ascii=False, indent=2), encoding='utf-8')
    print('PASS: ' + name, flush=True)


class Form(HTMLParser):
    def __init__(self, text):
        super().__init__()
        self.inputs = {}
        self.feed(text)

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == 'input' and attrs.get('name'):
            self.inputs[attrs['name']] = attrs.get('value', '')


class Client:
    def __init__(self):
        self.cookies = http.cookiejar.CookieJar()
        self.opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(self.cookies))
        token = base64.b64encode((ACCESS['gate_username'] + ':' + ACCESS['gate_password']).encode()).decode()
        self.authorization = 'Basic ' + token

    def request(self, path, data=None):
        headers = {'Authorization': self.authorization, 'User-Agent': 'JPetStore-Demo-Verification/1.0'}
        if data is not None:
            headers['Content-Type'] = 'application/x-www-form-urlencoded'
            data = urllib.parse.urlencode(data).encode('utf-8')
        request = urllib.request.Request(BASE + path, data=data, headers=headers)
        with self.opener.open(request, timeout=75) as response:
            return response.read().decode('utf-8'), response.headers, response.url

    def login(self):
        body, _, _ = self.request('/account/signon', {'username': ACCESS['app_username'], 'password': ACCESS['app_password']})
        assert 'Sign Out' in body, 'Login failed'


def security():
    context = ssl.create_default_context()
    with socket.create_connection((HOST, 443), timeout=10) as raw:
        with context.wrap_socket(raw, server_hostname=HOST) as connection:
            cert = connection.getpeercert()
            record('trusted_tls_ip_certificate', {'protocol': connection.version(), 'subjectAltName': cert['subjectAltName'], 'expires': cert['notAfter']})
    for path in ['/account', '/account/new', '/recommendation']:
        try:
            urllib.request.urlopen(BASE + path, timeout=10)
            raise AssertionError('Unauthenticated path was public: ' + path)
        except urllib.error.HTTPError as error:
            assert error.code == 401, 'Expected demo gate'
    record('unauthenticated_gate', 'Login, signup and AI paths return 401 without the separate demo password')

    class NoRedirect(urllib.request.HTTPRedirectHandler):
        def redirect_request(self, *args, **kwargs):
            return None

    opener = urllib.request.build_opener(NoRedirect())
    for path in ['/account', '/account/new']:
        try:
            opener.open('http://' + HOST + path, timeout=10)
            raise AssertionError('HTTP form was exposed')
        except urllib.error.HTTPError as error:
            assert error.code == 308 and error.headers['Location'] == BASE + path
            assert '<form' not in error.read().decode('utf-8')
    record('http_only_redirects', 'HTTP login and signup return 308 with no application form')
    client = Client()
    body, headers, _ = client.request('/catalog')
    assert 'JPetStore' in body
    cookies = headers.get_all('Set-Cookie', [])
    session = next(value for value in cookies if value.startswith('JSESSIONID='))
    assert all(flag in session.lower() for flag in ['secure', 'httponly', 'samesite=lax'])
    record('secure_session_cookie', 'Secure; HttpOnly; SameSite=Lax')
    try:
        with socket.create_connection((HOST, 8080), timeout=3):
            raise AssertionError('Tomcat port is publicly reachable')
    except (TimeoutError, OSError):
        record('tomcat_port_blocked', 'Public TCP 8080 connection failed')


def initial():
    client = Client()
    client.request('/account/new', {
        'username': ACCESS['app_username'], 'password': ACCESS['app_password'],
        'repeatedPassword': ACCESS['app_password'], 'firstName': 'Demo', 'lastName': 'Student',
        'email': 'demo@example.invalid', 'phone': '000-0000-0000', 'address1': 'Demo address',
        'address2': '', 'city': 'Seoul', 'state': 'Demo', 'zip': '00000', 'country': 'KR',
        'languagePreference': 'english', 'favouriteCategoryId': 'DOGS',
    })
    client.login()
    record('signup_and_login', 'Dedicated demo account created with a generated temporary password')
    body, _, _ = client.request('/catalog/searchProducts?keyword=fish')
    assert 'FI-SW-01' in body
    body, _, _ = client.request('/catalog/viewProduct?productId=K9-BD-01')
    assert '동물 상세정보' in body and 'Canis familiaris' in body
    record('catalog_search_and_animal_details', 'Fish search and Bulldog species/care information rendered')
    client.request('/cart/addItem?workingItemId=EST-1')
    client.request('/order/new')
    client.request('/order/new', {'cardType': 'Visa', 'creditCard': '9999 9999 9999 9999', 'expiryDate': '12/2030'})
    body, _, _ = client.request('/order/new', {'confirmed': 'true'})
    assert 'Thank you, your order has been submitted.' in body
    order_id = re.search(r'Order #\s*(\d+)', body).group(1)
    record('demo_order', {'orderId': order_id, 'item': 'EST-1', 'payment': 'Fake card only; no payment gateway'})
    path = '/catalog/viewProduct?productId=FI-SW-01'
    body, _, _ = client.request(path)
    token = Form(body).inputs['csrfToken']
    review = '한글 리뷰 배포 검증: 시연 환경에서 정상 저장됩니다.'
    client.request('/review/save', {'productId': 'FI-SW-01', 'rating': '5', 'content': review, 'csrfToken': token})
    body, _, _ = client.request(path)
    assert review in body, 'Korean review round trip failed'
    fields = Form(body).inputs
    review += ' 수정 완료.'
    client.request('/review/save', {'productId': 'FI-SW-01', 'reviewId': fields['reviewId'], 'rating': '4',
                                   'content': review, 'csrfToken': fields['csrfToken']})
    body, _, _ = client.request(path)
    assert review in body
    state = {'order_id': order_id, 'product_id': 'FI-SW-01', 'review': review}
    (PRIVATE / 'verification-state.json').write_text(json.dumps(state, ensure_ascii=False), encoding='utf-8')
    record('korean_review_save_edit_refresh', {'productId': 'FI-SW-01', 'content': review})


def persistence():
    state = json.loads((PRIVATE / 'verification-state.json').read_text(encoding='utf-8'))
    client = Client()
    client.login()
    body, _, _ = client.request('/catalog/viewProduct?productId=' + state['product_id'])
    assert state['review'] in body
    body, _, _ = client.request('/order/view?orderId=' + state['order_id'])
    assert 'Order #' + state['order_id'] in body
    record('database_persistence_after_restart', 'New login, saved Korean review and demo order survived the documented restart')


def ai():
    client = Client()
    client.login()
    body, _, _ = client.request('/recommendation')
    token = Form(body).inputs['csrfToken']
    client.request('/recommendation', {'noPets': 'true', 'categoryId': 'DOGS', 'currentPets': '', 'csrfToken': token})
    body, _, _ = client.request('/recommendation/chat/start', {'csrfToken': token})
    answers = [
        '아파트에서 혼자 살고 있고 작은 생활 공간입니다. 매일 한 시간 정도 산책과 돌봄이 가능합니다.',
        '반려견 양육은 처음입니다. 차분한 성격을 선호하고 매일 꾸준히 돌볼 수 있습니다.',
        '규칙적인 산책과 실내 놀이를 하겠습니다. 털 관리는 일주일에 여러 번 가능합니다.',
        '차분한 동물이 좋습니다. 건강 관리와 정기 진료에 필요한 예산을 마련할 수 있습니다.',
        '혼자 있는 시간은 하루 네 시간 정도이며, 휴일에는 함께 지낼 수 있습니다.',
        '매일 한 시간 산책할 수 있고, 정기적인 훈련도 할 계획입니다.',
        '앞서 말한 주거 환경과 관리 가능 시간을 기준으로 가장 적합한 후보 하나를 추천해 주세요.',
    ]
    turns = 0
    while '추천 결과' not in body and turns < len(answers):
        (PRIVATE / ('ai-' + str(turns) + '.html')).write_text(body, encoding='utf-8')
        if 'recommendation-error' in body or 'AI 서버가 요청을 처리하지 못했습니다' in body:
            raise AssertionError('Live Claude request failed; inspect private response and sanitized server status')
        assert 'name="answer"' in body, 'Claude did not produce a question'
        print('Claude question received: ' + str(turns + 1), flush=True)
        time.sleep(11)
        body, _, _ = client.request('/recommendation/chat/answer', {'answer': answers[turns], 'csrfToken': token})
        turns += 1
    (PRIVATE / 'ai-result.html').write_text(body, encoding='utf-8')
    assert '추천 결과' in body, 'Claude recommendation did not complete'
    assert '내 답변과 맞은 점' in body and 'viewProduct?productId=' in body
    record('live_claude_recommendation', {'answersSubmitted': turns, 'result': 'A candidate product and matching reasons rendered through the deployed app'})


mode = sys.argv[1]
{'security': security, 'initial': initial, 'persistence': persistence, 'ai': ai}[mode]()
