# 使用言語

GitHub API から各リポジトリの既定ブランチの言語統計を取得しました．
合算ではサブモジュールと，同じ所有者がGHCRで配布するコンテナのソースを再帰的にたどり，同じリポジトリは一度だけ数えます．
コンテナの参照元は `Dockerfile`，`tests/containers/Dockerfile`，`tests/containers/run.sh` です．
割合は各集計の合計バイト数から求め，棒の長さは各グラフの1位を基準にしています．

## 本体のみ

![本体のみの使用言語の割合](languages.svg)

| 順位 | 言語 | バイト数 | 割合 |
| ---: | :--- | ---: | ---: |
| 1 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Ruby | 106375 | 29.82% |
| 2 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_go.svg" width="18" height="18" alt=""> Go Template | 44158 | 12.38% |
| 3 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_lua.svg" width="18" height="18" alt=""> Lua | 40097 | 11.24% |
| 4 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shell.svg" width="18" height="18" alt=""> Shell | 26554 | 7.44% |
| 5 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_toml.svg" width="18" height="18" alt=""> TOML | 23898 | 6.70% |
| 6 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ini.svg" width="18" height="18" alt=""> INI | 23858 | 6.69% |
| 7 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_markdown.svg" width="18" height="18" alt=""> Markdown | 20708 | 5.81% |
| 8 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_json.svg" width="18" height="18" alt=""> JSON | 18252 | 5.12% |
| 9 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_yaml.svg" width="18" height="18" alt=""> YAML | 14331 | 4.02% |
| 10 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xml.svg" width="18" height="18" alt=""> XML | 13887 | 3.89% |
| 11 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Gemfile.lock | 9244 | 2.59% |
| 12 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/default_file.svg" width="18" height="18" alt=""> Text | 4047 | 1.13% |
| 13 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Git Attributes | 2739 | 0.77% |
| 14 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xorg.svg" width="18" height="18" alt=""> XCompose | 2650 | 0.74% |
| 15 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Ignore List | 2381 | 0.67% |
| 16 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_vim.svg" width="18" height="18" alt=""> Vim Script | 1575 | 0.44% |
| 17 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_docker.svg" width="18" height="18" alt=""> Dockerfile | 1017 | 0.29% |
| 18 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_graphql.svg" width="18" height="18" alt=""> GraphQL | 747 | 0.21% |
| 19 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_dotenv.svg" width="18" height="18" alt=""> Dotenv | 200 | 0.06% |

## サブモジュール・コンテナ込み

![サブモジュール・コンテナ込みの使用言語の割合](languages-with-submodules.svg)

| 順位 | 言語 | バイト数 | 割合 |
| ---: | :--- | ---: | ---: |
| 1 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_glsl.svg" width="18" height="18" alt=""> GLSL | 301322 | 32.58% |
| 2 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shell.svg" width="18" height="18" alt=""> Shell | 225811 | 24.42% |
| 3 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Ruby | 106375 | 11.50% |
| 4 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_lua.svg" width="18" height="18" alt=""> Lua | 85882 | 9.29% |
| 5 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_go.svg" width="18" height="18" alt=""> Go Template | 44158 | 4.78% |
| 6 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_toml.svg" width="18" height="18" alt=""> TOML | 23898 | 2.58% |
| 7 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ini.svg" width="18" height="18" alt=""> INI | 23858 | 2.58% |
| 8 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_markdown.svg" width="18" height="18" alt=""> Markdown | 20708 | 2.24% |
| 9 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shaderslang.svg" width="18" height="18" alt=""> Slang | 18966 | 2.05% |
| 10 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_json.svg" width="18" height="18" alt=""> JSON | 18252 | 1.97% |
| 11 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_yaml.svg" width="18" height="18" alt=""> YAML | 14331 | 1.55% |
| 12 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xml.svg" width="18" height="18" alt=""> XML | 13887 | 1.50% |
| 13 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Gemfile.lock | 9244 | 1.00% |
| 14 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/default_file.svg" width="18" height="18" alt=""> Text | 4047 | 0.44% |
| 15 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_docker.svg" width="18" height="18" alt=""> Dockerfile | 3724 | 0.40% |
| 16 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Git Attributes | 2739 | 0.30% |
| 17 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xorg.svg" width="18" height="18" alt=""> XCompose | 2650 | 0.29% |
| 18 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Ignore List | 2381 | 0.26% |
| 19 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_vim.svg" width="18" height="18" alt=""> Vim Script | 1575 | 0.17% |
| 20 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_graphql.svg" width="18" height="18" alt=""> GraphQL | 747 | 0.08% |
| 21 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_dotenv.svg" width="18" height="18" alt=""> Dotenv | 200 | 0.02% |

言語アイコン：[VSCode Icons](https://github.com/vscode-icons/vscode-icons)．
