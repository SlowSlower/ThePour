# ThePour

와인·위스키 등 주류를 마실 때마다 이름, 평점, 시음 노트, 사진을 기록하고 검색·통계로 되돌아보는 공유 시음 기록 웹앱(PWA)입니다.

## 현재 범위 (MVP)

- 닉네임 + PIN(4자 이상)으로 사용. 처음 쓰는 닉네임이면 입력한 PIN으로 새로 만들어집니다
- 믿는 지인끼리 쓰는 것을 전제로 한 앱입니다 (아래 "보안 범위" 참고)
- 같은 술은 하나의 "제품"으로 묶이고, 빈티지/평점/노트 등은 시음 기록마다 따로 저장
- Nose/Palate/Finish 태그 클릭 + 자유 서술 테이스팅 노트, Vivino 스타일 특성 슬라이더
- 구입일/구입처/구입가격 기록 + 제품별 구매 이력 그래프
- 재구매 의사 기록 + 피드 필터 + 지역별 재구매율
- 지역/생산자/구입처/태그 추천 칩 (이전에 입력한 값 포함)
- 통합 검색(작성자/주류명/생산지/테이스팅 노트), 가격대 필터
- 통계(총 기록 수, 평균 평점, 종류별 분포, 평점 추이, 자주 쓴 태그)
- PWA 설치 지원

## 시작하기

### 1. Supabase 프로젝트 준비

1. [supabase.com](https://supabase.com)에서 새 프로젝트를 만듭니다.
2. 프로젝트의 SQL Editor에서 `supabase/migrations/`의 SQL 파일을 번호 순서대로(0001부터) **모두** 실행합니다. 사진 버킷 `drink-photos`도 0001에서 만들어집니다.
3. Project Settings → API에서 `Project URL`과 `anon public` 키를 확인합니다.

### 2. 환경 변수 설정

```bash
cp .env.local.example .env.local
```

`.env.local`에 Supabase URL과 anon key를 채워 넣습니다.

### 3. 의존성 설치 및 개발 서버 실행

```bash
npm install
npm run dev
```

[http://localhost:3000](http://localhost:3000)에서 확인할 수 있습니다.

닉네임을 입력하고(`/welcome`) 첫 시음 기록을 남겨보세요.

## 기술 스택

- Next.js (App Router, TypeScript), Tailwind CSS + shadcn/ui
- Supabase (Postgres + Storage)
- recharts (통계/구매 이력 차트)
- `@ducanh2912/next-pwa` (PWA)

## 배포

- 운영 주소: https://the-pour-green.vercel.app (Vercel)
- `main`에 push하면 Vercel이 자동으로 운영에 배포합니다.
- Vercel 프로젝트에 `.env.local`과 같은 환경 변수 2개가 필요합니다. `NEXT_PUBLIC_` 값은 빌드에 포함되므로 바꾼 뒤에는 재배포해야 합니다.
- DB 마이그레이션은 자동으로 적용되지 않습니다. SQL Editor에서 직접 실행합니다.
- 상단 바 오른쪽에 `버전 · 커밋`이 표시됩니다. 의미 있는 변경마다 `package.json`의 `version`을 올립니다.

## 보안 범위

PIN은 다른 사람의 닉네임을 실수로 쓰는 것을 막는 정도의 장치입니다. 시음 기록, 제품, 사진은 anon 키만 있으면 누구나 읽고 쓸 수 있으니 민감한 내용은 적지 마세요. 공개 서비스로 키우려면 Supabase Auth와 `auth.uid()` 기반 RLS로 바꿔야 합니다.

PIN 변경 기능은 없습니다. PIN을 잊으면 SQL Editor에서 초기화한 뒤 새 PIN으로 접속합니다.

```sql
update profiles set pin_hash = null where display_name = '닉네임';
```

## 문제 해결

- **화면은 뜨는데 데이터가 안 나올 때:** Supabase 프로젝트가 일시 정지되었는지 대시보드에서 확인합니다.
