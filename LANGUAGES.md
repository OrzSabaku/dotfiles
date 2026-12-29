# 使用言語

GitHub API から各リポジトリの既定ブランチの言語統計を取得しました．
サブモジュール込みの集計では，同じリポジトリは一度だけ数えています．
割合は各集計の合計バイト数から求め，棒の長さは各グラフの1位を基準にしています．

## 本体のみ

![本体のみの使用言語の割合](languages.svg)

| 順位 | 言語 | バイト数 | 割合 |
| ---: | :--- | ---: | ---: |
| 1 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Ruby | 75511 | 24.46% |
| 2 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_go.svg" width="18" height="18" alt=""> Go Template | 42579 | 13.79% |
| 3 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_lua.svg" width="18" height="18" alt=""> Lua | 40098 | 12.99% |
| 4 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ini.svg" width="18" height="18" alt=""> INI | 23858 | 7.73% |
| 5 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_markdown.svg" width="18" height="18" alt=""> Markdown | 20024 | 6.49% |
| 6 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shell.svg" width="18" height="18" alt=""> Shell | 19689 | 6.38% |
| 7 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_toml.svg" width="18" height="18" alt=""> TOML | 19395 | 6.28% |
| 8 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_json.svg" width="18" height="18" alt=""> JSON | 17677 | 5.73% |
| 9 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xml.svg" width="18" height="18" alt=""> XML | 13887 | 4.50% |
| 10 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_yaml.svg" width="18" height="18" alt=""> YAML | 12306 | 3.99% |
| 11 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Gemfile.lock | 9824 | 3.18% |
| 12 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/default_file.svg" width="18" height="18" alt=""> Text | 4047 | 1.31% |
| 13 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Git Attributes | 2739 | 0.89% |
| 14 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xorg.svg" width="18" height="18" alt=""> XCompose | 2650 | 0.86% |
| 15 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Ignore List | 2193 | 0.71% |
| 16 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_vim.svg" width="18" height="18" alt=""> Vim Script | 1575 | 0.51% |
| 17 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_graphql.svg" width="18" height="18" alt=""> GraphQL | 435 | 0.14% |
| 18 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_dotenv.svg" width="18" height="18" alt=""> Dotenv | 200 | 0.06% |

## サブモジュール込み

![サブモジュール込みの使用言語の割合](languages-with-submodules.svg)

| 順位 | 言語 | バイト数 | 割合 |
| ---: | :--- | ---: | ---: |
| 1 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_glsl.svg" width="18" height="18" alt=""> GLSL | 301322 | 34.50% |
| 2 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shell.svg" width="18" height="18" alt=""> Shell | 218237 | 24.99% |
| 3 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_lua.svg" width="18" height="18" alt=""> Lua | 85883 | 9.83% |
| 4 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Ruby | 75511 | 8.65% |
| 5 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_go.svg" width="18" height="18" alt=""> Go Template | 42579 | 4.88% |
| 6 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ini.svg" width="18" height="18" alt=""> INI | 23858 | 2.73% |
| 7 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_markdown.svg" width="18" height="18" alt=""> Markdown | 20024 | 2.29% |
| 8 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_toml.svg" width="18" height="18" alt=""> TOML | 19395 | 2.22% |
| 9 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shaderslang.svg" width="18" height="18" alt=""> Slang | 18966 | 2.17% |
| 10 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_json.svg" width="18" height="18" alt=""> JSON | 17677 | 2.02% |
| 11 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xml.svg" width="18" height="18" alt=""> XML | 13887 | 1.59% |
| 12 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_yaml.svg" width="18" height="18" alt=""> YAML | 12306 | 1.41% |
| 13 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Gemfile.lock | 9824 | 1.12% |
| 14 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/default_file.svg" width="18" height="18" alt=""> Text | 4047 | 0.46% |
| 15 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Git Attributes | 2739 | 0.31% |
| 16 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xorg.svg" width="18" height="18" alt=""> XCompose | 2650 | 0.30% |
| 17 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Ignore List | 2193 | 0.25% |
| 18 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_vim.svg" width="18" height="18" alt=""> Vim Script | 1575 | 0.18% |
| 19 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_graphql.svg" width="18" height="18" alt=""> GraphQL | 435 | 0.05% |
| 20 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_dotenv.svg" width="18" height="18" alt=""> Dotenv | 200 | 0.02% |

言語アイコン：[VSCode Icons](https://github.com/vscode-icons/vscode-icons)．
