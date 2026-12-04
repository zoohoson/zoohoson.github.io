source "https://rubygems.org"

# 로컬·CI 모두 Ruby 3.4 + Jekyll 4.x (GitHub Actions 빌드). 실행법은 README.md
gem "jekyll", "~> 4.3"
gem "jekyll-theme-hydejack", "~> 9.2"

# Ruby 3에서 `jekyll serve`에 필요
gem "webrick"

# 수식: KaTeX 서버 렌더링(빌드 때 HTML로 변환). ExecJS가 node를 런타임으로 사용(CI 러너 기본 포함, 로컬은 brew install node)
gem "kramdown-math-katex"

group :jekyll_plugins do
  gem "jekyll-feed"
  gem "jekyll-paginate"
  gem "jekyll-redirect-from"
  gem "jekyll-seo-tag"
  gem "jekyll-sitemap"
  gem "jekyll-include-cache"
  gem "jekyll-last-modified-at"
end

gem "html-proofer", "~> 5.0", group: :test
