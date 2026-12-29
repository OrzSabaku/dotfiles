# 使用言語

GitHub API から各リポジトリの既定ブランチの言語統計を取得しました．
サブモジュール込みの集計では，同じリポジトリは一度だけ数えています．
割合は各集計の合計バイト数から求め，棒の長さは各グラフの1位を基準にしています．

## 本体のみ

![本体のみの使用言語の割合](languages.svg)

| 順位 | 言語 | バイト数 | 割合 |
| ---: | :--- | ---: | ---: |
| 1 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Ruby | 80431 | 25.38% |
| 2 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_go.svg" width="18" height="18" alt=""> Go Template | 41259 | 13.02% |
| 3 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_lua.svg" width="18" height="18" alt=""> Lua | 40097 | 12.65% |
| 4 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ini.svg" width="18" height="18" alt=""> INI | 23858 | 7.53% |
| 5 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shell.svg" width="18" height="18" alt=""> Shell | 21785 | 6.87% |
| 6 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_markdown.svg" width="18" height="18" alt=""> Markdown | 21463 | 6.77% |
| 7 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_toml.svg" width="18" height="18" alt=""> TOML | 21224 | 6.70% |
| 8 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_json.svg" width="18" height="18" alt=""> JSON | 17677 | 5.58% |
| 9 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xml.svg" width="18" height="18" alt=""> XML | 13887 | 4.38% |
| 10 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_yaml.svg" width="18" height="18" alt=""> YAML | 12177 | 3.84% |
| 11 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Gemfile.lock | 9204 | 2.90% |
| 12 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/default_file.svg" width="18" height="18" alt=""> Text | 4047 | 1.28% |
| 13 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Git Attributes | 2739 | 0.86% |
| 14 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xorg.svg" width="18" height="18" alt=""> XCompose | 2650 | 0.84% |
| 15 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Ignore List | 2209 | 0.70% |
| 16 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_vim.svg" width="18" height="18" alt=""> Vim Script | 1575 | 0.50% |
| 17 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_graphql.svg" width="18" height="18" alt=""> GraphQL | 435 | 0.14% |
| 18 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_dotenv.svg" width="18" height="18" alt=""> Dotenv | 200 | 0.06% |

## サブモジュール込み

![サブモジュール込みの使用言語の割合](languages-with-submodules.svg)

| 順位 | 言語 | バイト数 | 割合 |
| ---: | :--- | ---: | ---: |
| 1 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_glsl.svg" width="18" height="18" alt=""> GLSL | 301322 | 34.18% |
| 2 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shell.svg" width="18" height="18" alt=""> Shell | 220333 | 24.99% |
| 3 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_lua.svg" width="18" height="18" alt=""> Lua | 85882 | 9.74% |
| 4 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Ruby | 80431 | 9.12% |
| 5 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_go.svg" width="18" height="18" alt=""> Go Template | 41259 | 4.68% |
| 6 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ini.svg" width="18" height="18" alt=""> INI | 23858 | 2.71% |
| 7 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_markdown.svg" width="18" height="18" alt=""> Markdown | 21463 | 2.43% |
| 8 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_toml.svg" width="18" height="18" alt=""> TOML | 21224 | 2.41% |
| 9 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shaderslang.svg" width="18" height="18" alt=""> Slang | 18966 | 2.15% |
| 10 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_json.svg" width="18" height="18" alt=""> JSON | 17677 | 2.01% |
| 11 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xml.svg" width="18" height="18" alt=""> XML | 13887 | 1.58% |
| 12 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_yaml.svg" width="18" height="18" alt=""> YAML | 12177 | 1.38% |
| 13 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Gemfile.lock | 9204 | 1.04% |
| 14 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/default_file.svg" width="18" height="18" alt=""> Text | 4047 | 0.46% |
| 15 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Git Attributes | 2739 | 0.31% |
| 16 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xorg.svg" width="18" height="18" alt=""> XCompose | 2650 | 0.30% |
| 17 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Ignore List | 2209 | 0.25% |
| 18 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_vim.svg" width="18" height="18" alt=""> Vim Script | 1575 | 0.18% |
| 19 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_graphql.svg" width="18" height="18" alt=""> GraphQL | 435 | 0.05% |
| 20 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_dotenv.svg" width="18" height="18" alt=""> Dotenv | 200 | 0.02% |

言語アイコン：[VSCode Icons](https://github.com/vscode-icons/vscode-icons)．
