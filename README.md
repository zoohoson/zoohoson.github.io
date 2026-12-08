# zoohoson.github.io

HOLOG 기술 블로그

- 구성: Jekyll 4 + Hydejack v9.2.1 Free(gem, GPL-3.0)
- 배포: `master` 푸시 → GitHub Actions `pages-deploy.yml`(빌드 → html-proofer → Pages)
- 이력: 2026-11 Hydejack 6.4.0 → v9.2.1 이전. 메뉴 체계·사이드바 모양·URL은 v6 그대로

## 1. 사이트 구조

```
HOLOG (https://zoohoson.github.io)
├── Home          /                          최신 글 8개/페이지
├── Dlog ▾        /category/dlog/            Data, Develop
│   ├── Algorithm   /tag/dlog-algorithm/       백준 풀이
│   ├── ML          /tag/dlog-ml/
│   ├── Git         /tag/dlog-git/
│   ├── Linux       /tag/dlog-linux/
│   ├── Web         /tag/dlog-web/
│   └── Proteomics  /tag/dlog-proteomics/
├── Documents ▾   /category/doc/
│   ├── Article     /tag/doc-article/          논문 리뷰(옛 뉴스 스크랩 113건은 비공개)
│   └── Book        /tag/doc-book/             서평
├── About         /about/
└── Search        /search/                   사이드바 검색창(tipuesearch)
```

- 글 URL: `/<카테고리>/YYYY/MM/DD/<slug>/`, 2021년부터 동일
- 게시 글의 카테고리 변경 시 URL도 변경 → 변경 금지
- 메뉴 설정
  - `menu: true` 페이지·카테고리를 `order` 순 표시
  - `submenu: true` 카테고리 아래에 `_featured_tags`(front matter `category: <slug>`) 접이식 표시
  - 글 0건 태그도 표시

## 2. 로컬 실행

```bash
~/pjt/techlog/zoohoson.github.io/tools/preview.sh    # 초안 포함 미리보기, 브라우저 자동 열림
```

- 주소: http://127.0.0.1:4000, 파일 저장 시 자동 새로고침(livereload), 종료는 Ctrl+C
- 옵션: `PORT=4001`(포트 변경), `NO_OPEN=1`(브라우저 자동 열기 끔)
- 최초 1회 준비

  ```bash
  brew install ruby@3.4 node
  cd ~/pjt/techlog/zoohoson.github.io
  export PATH="/opt/homebrew/opt/ruby@3.4/bin:$PATH"
  bundle config set --local path vendor/bundle
  bundle install
  ```

- Ruby: Homebrew `ruby@3.4`(CI와 같은 버전 유지). 시스템 Ruby 2.6 사용 불가
- node: 수식(KaTeX) 빌드용 JS 런타임. CI 러너에는 기본 포함
- `_config.yml` 수정 후 서버 재시작 필요
- 푸시 전 점검(CI와 같은 명령)

  ```bash
  JEKYLL_ENV=production bundle exec jekyll build
  bundle exec htmlproofer _site --disable-external --allow-missing-href
  ```

## 3. 글 작성

### 3.1 공통 규칙

- 파일: `_posts/` 아래 `YYYY-MM-DD-<slug>.md`
  - 폴더는 URL과 무관. 관례: `dlog/<태그>/`, `book/`, `article/<연도>/`
  - 초안: `_drafts/<slug>.md`(날짜 없음), 검토·배포 절차는 §3.5
  - 옛 메모(2021~2023 초안 10개): `_notes/`(빌드·미리보기 대상 아님)
- slug: 영문 소문자·하이픈·키워드 조합(예: `lora-paper-review`, `boj-1753-dijkstra`). 게시 후 변경 금지, 불가피하면 `redirect_from`
- 비공개: `published: false`
- 이미지: `assets/<카테고리>/<연도>/`, 의미 있는 파일명 + alt
- 카테고리·태그(사이드바 메뉴와 1:1)

  | 메뉴 | `categories` | `tags` |
  |---|---|---|
  | Dlog > Algorithm · ML · Git · Linux · Web · Proteomics | `dlog` | `algorithm` · `ml` · `git` · `linux` · `web` · `proteomics` |
  | Documents > Article · Book | `doc` | `article` · `book` |

- front matter

  ```yaml
  ---
  layout: post
  title: 'LoRA 논문 리뷰: 저랭크 행렬로 LLM 파인튜닝 비용 줄이기'   # 검색어 + 구체성
  description: >                                                    # 80~120자, 검색 결과 스니펫
    LoRA(2021) 요약. 동결 가중치에 저랭크 행렬 BA를 더하는 구조, 랭크 선택, 전체 파인튜닝 대비 성능·메모리 비교.
  categories: doc
  tags: article
  image: /assets/doc/2026/lora-overview.png                          # 공유 미리보기(og:image)
  comments: true
  # redirect_from: [/old/url/]                                        # URL 변경이 불가피할 때만
  ---
  ```

### 3.2 수식(KaTeX)

- 방식: 빌드 시 서버 렌더링(kramdown-math-katex) → HTML 변환. 페이지별 설정·브라우저 JS 불필요
- 문법(kramdown)
  - 인라인: 문장 안에 `$$\hat{y} = \sigma(w^\top x)$$`
  - 블록: 앞뒤 빈 줄 + `$$ ... $$`
  - `$` 한 개 구분자는 미지원
  - 표 안 수식의 `|`는 `\vert`로 표기
- 버전: KaTeX 0.17.0(katex gem 0.11.0)
  - CSS·글꼴: `assets/bower_components/katex/dist`(테마 내장 0.11.1 덮어씀, woff2만 포함)
  - katex gem 업그레이드 시 CSS·글꼴도 같은 버전으로 교체

### 3.3 논문 리뷰(Documents > Article)

- 제목: `<논문 약칭> 논문 리뷰: <핵심 기여 한 줄>`
- 본문 구성
  1. 3줄 요약
  2. 논문 정보: 제목·저자·연도·학회, arXiv·코드 링크
  3. 문제 정의: 기존 방법의 한계
  4. 방법: 핵심 아이디어, 수식
  5. 실험: 핵심 수치만 표로 재작성
  6. 한계·후속 연구
  7. 구현 포인트: 코드 조각, 재현 시 주의점
  8. 시리즈 연결: 이전·다음 논문 링크
- 저작권
  - 그림은 직접 다시 그리는 것이 원칙
  - 원본 그림 사용 시 arXiv 라이선스 확인 후 출처 표기
  - 본문 문장 번역 전재 금지 → 요약·재서술

### 3.4 백준 풀이(Dlog > Algorithm)

- 제목: `백준 <번호> <문제 이름> - <언어> 풀이 (<알고리즘 분류>)`. 예: `백준 1753 최단경로 - Python 풀이 (다익스트라)`
- slug: `boj-<번호>-<알고리즘>`
- 본문 구성: 문제 요약·링크 → 접근 → 시간복잡도 → 코드 → 틀린 시도·반례 → 관련 문제
- 문제 원문 전재 금지 → 요약 + 원문 링크

### 3.5 검토·배포 절차

- 배포 = `master` 브랜치를 origin에 push(Actions 자동 실행). 로컬 커밋, 다른 브랜치 push는 배포 아님
- 초안(`_drafts/`)은 CI 빌드에서 제외 → push해도 사이트에 미노출. 단 저장소가 public이라 원문은 GitHub에 공개 → 검토 전 초안은 커밋 안 함
- 순서
  1. 작성: `_drafts/<slug>.md`, 이미지는 `assets/doc/<연도>/`
  2. 검토: `tools/preview.sh` → 홈 최상단 또는 `/doc/<오늘 날짜>/<slug>/`
  3. 수정 반복(저장 시 자동 새로고침)
  4. 게시 확정: `_posts/<폴더>/YYYY-MM-DD-<slug>.md`로 이동(날짜 = 게시일)
  5. 점검: §2 푸시 전 점검 명령(production 빌드 + html-proofer)
  6. 배포: 커밋 → `git push origin master` → `gh run list --repo zoohoson/zoohoson.github.io`로 성공 확인
  7. 색인 요청: README §5.5
- 시리즈 허브 글의 링크는 해당 편 게시 후 추가(미게시 글 링크는 html-proofer 실패 원인)

## 4. 운영 메모

- 검색: tipuesearch(`/search/`). 인덱스는 빌드 시 공개 글로 생성, 스크립트는 검색 페이지에서만 로드
- 피드
  - `/feed.xml`: Atom(jekyll-feed), 일반 피드 리더용
  - `/rss.xml`: RSS 2.0(`rss.xml` 템플릿, 최근 30편 전문, 상대 경로 → 절대 URL), 네이버 서치어드바이저 제출용(Atom은 형식 오류로 거부됨)
- 댓글: Disqus(`zooho`), identifier는 v6와 같은 `page.id`
- 분석: GA4 `G-4QJJTRVPXK`. push-state 페이지 전환은 GA4 향상된 측정(브라우저 기록 이벤트)으로 수집
- 테마 덮어쓰기(Hydejack 업그레이드 시 gem 원본과 비교 필요)

  | 파일 | 이유 |
  |---|---|
  | `_includes/body/nav.html` | 접이식 하위 메뉴(v6 커스텀 이식) |
  | `_includes/body/sidebar-sticky.html` | v6 사이드바 배치: 메뉴 → 검색창 → 프로필 → 소개 → 소셜 |
  | `_includes/body/analytics.html` | 원본은 UA 전용 → GA4 |
  | `_includes/my-comments.html` | Disqus identifier를 v6 값(`page.id`)으로 유지 |
  | `_layouts/list.html` | 글 0건 태그에서 전체 글이 나오는 문제 수정 |
  | `_sass/my-inline.scss` | v6 사이드바 모양: 왼쪽 정렬, 메뉴 구분선, 하위 메뉴, 흰 검색창, 제목 장식선·링크 밑줄 제거 |
  | `assets/bower_components/katex/dist/` | KaTeX CSS·글꼴을 렌더러 버전(0.17.0)에 맞춤 |

## 5. 검색 노출(SEO) 가이드

### 5.1 요약

- 순위 결정 요인: 콘텐츠. 기술 작업은 감점 방지 수준이고, 사이트 기반은 2026-11 테마 이전으로 완료
- 운영 방식: 실제 검색되는 롱테일 질문 1개에 글 1편, 직접 실험한 근거(코드·측정값·환경·실패 사례) 포함
- Google AI Overviews·AI Mode: 일반 검색과 같은 색인·랭킹 → 별도 GEO 작업·`llms.txt` 불필요(Google 가이드 2026-05)

### 5.2 사이트 기반 현황 (2026-12)

| 항목 | 상태 |
|---|---|
| 메타·구조화 데이터 | jekyll-seo-tag: title·description·canonical·OG, JSON-LD(홈 `WebSite`, 글 `BlogPosting`) |
| 사이트맵·robots | jekyll-sitemap 자동 생성(`/sitemap.xml`, git 기반 `lastmod`), robots `Allow: /` + Sitemap |
| 언어·분석 | `<html lang="ko">`, GA4 1회 삽입 |
| 품질 신호 | 뉴스 전재 113건 비공개, 중복 URL 제거. 사이트 단위 품질 신호 때문에 재공개 금지 |
| 성능 | 검색 인덱스·jQuery는 검색 페이지에서만 로드, 수식은 서버 렌더링 |
| 소유 확인 | Google(HTML 파일 `googled66…`), 네이버(HTML 파일 `naver3f51…`, 2026-12-09 재등록) |
| 제출 현황 | 네이버: 사이트맵·RSS(`/rss.xml`) 제출 완료(2026-12-09) / Search Console: 사이트맵 재제출, Bing 등록(절차: `~/pjt/techlog/todo.md` §2.1) |

### 5.3 쓰기 전: 주제·키워드

- 수요 확인 도구: Google 자동완성·관련 검색어, Search Console 실적(기존 노출 쿼리), Google Trends, 네이버 데이터랩·검색광고 키워드 도구
- 롱테일 우선: "트랜스포머" 대신 "PyTorch 트랜스포머 직접 구현 양자화 속도 비교"
- 한·영 병기: `양자화(Quantization)`처럼 제목·본문에 함께 표기(기술 용어는 영문 검색량이 많음)
- 토픽 클러스터: 허브 글(시리즈 목차)과 각 편, 관련 논문 리뷰를 상호 링크

### 5.4 쓸 때: 체크리스트

- [ ] title: 핵심 키워드를 앞쪽에, 구체적으로. 예: `[MLops] - overview` → `MLOps 파이프라인 개요: 데이터·모델·코드 관리 포인트`
- [ ] description: 80~120자 직접 작성(미작성 시 첫 단락이 잘려 들어감)
- [ ] slug: 영문 소문자·하이픈·키워드, 게시 후 변경 금지
- [ ] 첫 문단: 결론 3줄(스니펫·AI 요약의 인용 위치)
- [ ] 구조: H2 → H3 계층, 표·코드블록. Hydejack Free는 자동 목차가 없으므로 긴 글은 본문 앞에 목차 링크
- [ ] 경험 근거: 실행 환경·버전, 측정 방법, 재현 저장소 링크, 실패 사례
- [ ] 이미지: 의미 있는 파일명, alt, 적정 해상도(가능하면 WebP), 대표 이미지는 `image:`
- [ ] 내부 링크: 시리즈 이전·다음 편, 허브 글, 관련 논문 리뷰
- [ ] 버전 의존 글 수정 시 본문에 수정 내용 기록(수정일은 git 기반 자동 표시)

### 5.5 게시 직후

- Search Console > URL 검사 > 색인 생성 요청
- 네이버 서치어드바이저 > 요청 > 웹 페이지 수집
- 외부 공유: LinkedIn·GeekNews·Velog 등에는 요약 + 원문 링크만(전문 복제는 중복 콘텐츠). 전문 게시는 canonical 지정 가능한 곳(Medium import)만
- 실험 코드 저장소 README와 글 상호 링크

### 5.6 월간 점검

- Search Console 실적: 쿼리별 노출·클릭·CTR·평균 순위
  - 노출 많고 CTR 낮음 → title·description 수정
  - 평균 순위 8~20위 쿼리 → 해당 글 보강, 내부 링크 추가
  - '페이지 색인 생성' 보고서의 제외 사유 확인
- GA4: 유입 경로, 체류 시간
- 기대치(일반 관측): 신규 글 색인 수일~수주, 순위 안정 수개월

### 5.7 금지 사항

- 본인 검색·반복 클릭으로 순위 올리기: 개인화 결과라 착시, 인위적 클릭은 조작 행위. 순위 확인은 Search Console
- `<meta name="keywords">`: Google 미사용
- robots.txt로 색인 제외: 크롤링 차단만 가능. 색인 제외는 `noindex` 메타 또는 `published: false`
- 링크 구매·상호 링크 교환, 검토 없는 AI 대량 생성: 스팸 정책 위반(scaled content abuse, 2026년 스팸 업데이트 단속 대상). AI 활용 자체는 허용
- 게시 글의 URL·카테고리 변경

### 5.8 출처

- [Google SEO 기본 가이드](https://developers.google.com/search/docs/fundamentals/seo-starter-guide) · [유용한 사용자 중심 콘텐츠](https://developers.google.com/search/docs/fundamentals/creating-helpful-content)
- [생성형 AI 검색 기능 최적화 가이드(2026-05)](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide)
- [스팸 정책](https://developers.google.com/search/docs/essentials/spam-policies) · [Site Reputation 정책 업데이트(2026-08)](https://developers.google.com/search/blog/2026/08/update-site-reputation-policy)
- [robots.txt 소개](https://developers.google.com/search/docs/crawling-indexing/robots/intro) · [사이트맵(priority·changefreq 무시)](https://developers.google.com/search/docs/crawling-indexing/sitemaps/build-sitemap) · [keywords 메타 미사용](https://developers.google.com/search/blog/2009/09/google-does-not-use-keywords-meta-tag)
- [네이버 서치어드바이저](https://searchadvisor.naver.com/) · [Bing Webmaster Tools](https://www.bing.com/webmasters)
