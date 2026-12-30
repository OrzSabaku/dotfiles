# 使用言語

GitHub API から各リポジトリの既定ブランチの言語統計を取得しました．
合算ではサブモジュールと，同じ所有者がGHCRで配布するコンテナのソースを再帰的にたどり，同じリポジトリは一度だけ数えます．
コンテナの参照元は `Dockerfile`，`tests/containers/Dockerfile`，`tests/containers/run.sh` です．
割合は各集計の合計バイト数から求め，棒の長さは各グラフの1位を基準にしています．

## 本体のみ

![本体のみの使用言語の割合](languages.svg)

| 順位 | 言語 | バイト数 | 割合 |
| ---: | :--- | ---: | ---: |
| 1 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Ruby | 96570 | 28.13% |
| 2 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_go.svg" width="18" height="18" alt=""> Go Template | 41621 | 12.13% |
| 3 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_lua.svg" width="18" height="18" alt=""> Lua | 40097 | 11.68% |
| 4 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shell.svg" width="18" height="18" alt=""> Shell | 26619 | 7.76% |
| 5 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ini.svg" width="18" height="18" alt=""> INI | 23858 | 6.95% |
| 6 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_toml.svg" width="18" height="18" alt=""> TOML | 22508 | 6.56% |
| 7 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_markdown.svg" width="18" height="18" alt=""> Markdown | 21836 | 6.36% |
| 8 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_json.svg" width="18" height="18" alt=""> JSON | 17677 | 5.15% |
| 9 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_yaml.svg" width="18" height="18" alt=""> YAML | 14331 | 4.18% |
| 10 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xml.svg" width="18" height="18" alt=""> XML | 13887 | 4.05% |
| 11 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Gemfile.lock | 9045 | 2.64% |
| 12 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/default_file.svg" width="18" height="18" alt=""> Text | 4047 | 1.18% |
| 13 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Git Attributes | 2739 | 0.80% |
| 14 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xorg.svg" width="18" height="18" alt=""> XCompose | 2650 | 0.77% |
| 15 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Ignore List | 2221 | 0.65% |
| 16 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_vim.svg" width="18" height="18" alt=""> Vim Script | 1575 | 0.46% |
| 17 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_docker.svg" width="18" height="18" alt=""> Dockerfile | 1017 | 0.30% |
| 18 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_graphql.svg" width="18" height="18" alt=""> GraphQL | 747 | 0.22% |
| 19 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_dotenv.svg" width="18" height="18" alt=""> Dotenv | 200 | 0.06% |

## サブモジュール・コンテナ込み

![サブモジュール・コンテナ込みの使用言語の割合](languages-with-submodules.svg)

| 順位 | 言語 | バイト数 | 割合 |
| ---: | :--- | ---: | ---: |
| 1 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_glsl.svg" width="18" height="18" alt=""> GLSL | 301322 | 33.07% |
| 2 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shell.svg" width="18" height="18" alt=""> Shell | 225876 | 24.79% |
| 3 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Ruby | 96570 | 10.60% |
| 4 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_lua.svg" width="18" height="18" alt=""> Lua | 85882 | 9.42% |
| 5 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_go.svg" width="18" height="18" alt=""> Go Template | 41621 | 4.57% |
| 6 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ini.svg" width="18" height="18" alt=""> INI | 23858 | 2.62% |
| 7 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_toml.svg" width="18" height="18" alt=""> TOML | 22508 | 2.47% |
| 8 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_markdown.svg" width="18" height="18" alt=""> Markdown | 21836 | 2.40% |
| 9 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shaderslang.svg" width="18" height="18" alt=""> Slang | 18966 | 2.08% |
| 10 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_json.svg" width="18" height="18" alt=""> JSON | 17677 | 1.94% |
| 11 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_yaml.svg" width="18" height="18" alt=""> YAML | 14331 | 1.57% |
| 12 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xml.svg" width="18" height="18" alt=""> XML | 13887 | 1.52% |
| 13 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Gemfile.lock | 9045 | 0.99% |
| 14 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/default_file.svg" width="18" height="18" alt=""> Text | 4047 | 0.44% |
| 15 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_docker.svg" width="18" height="18" alt=""> Dockerfile | 3724 | 0.41% |
| 16 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Git Attributes | 2739 | 0.30% |
| 17 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xorg.svg" width="18" height="18" alt=""> XCompose | 2650 | 0.29% |
| 18 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Ignore List | 2221 | 0.24% |
| 19 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_vim.svg" width="18" height="18" alt=""> Vim Script | 1575 | 0.17% |
| 20 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_graphql.svg" width="18" height="18" alt=""> GraphQL | 747 | 0.08% |
| 21 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_dotenv.svg" width="18" height="18" alt=""> Dotenv | 200 | 0.02% |

言語アイコン：[VSCode Icons](https://github.com/vscode-icons/vscode-icons)．
