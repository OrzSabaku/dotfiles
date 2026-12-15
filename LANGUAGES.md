# 使用言語

GitHub API から各リポジトリの既定ブランチの言語統計を取得しました．
サブモジュール込みの集計では，同じリポジトリは一度だけ数えています．
割合は各集計の合計バイト数から求め，棒の長さは各グラフの1位を基準にしています．

## 本体のみ

![本体のみの使用言語の割合](languages.svg)

| 順位 | 言語 | バイト数 | 割合 |
| ---: | :--- | ---: | ---: |
| 1 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Ruby | 51368 | 18.89% |
| 2 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_lua.svg" width="18" height="18" alt=""> Lua | 39957 | 14.69% |
| 3 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ini.svg" width="18" height="18" alt=""> INI | 26301 | 9.67% |
| 4 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_go.svg" width="18" height="18" alt=""> Go Template | 24770 | 9.11% |
| 5 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_toml.svg" width="18" height="18" alt=""> TOML | 22592 | 8.31% |
| 6 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_json.svg" width="18" height="18" alt=""> JSON | 21819 | 8.02% |
| 7 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shell.svg" width="18" height="18" alt=""> Shell | 20189 | 7.42% |
| 8 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_markdown.svg" width="18" height="18" alt=""> Markdown | 17395 | 6.40% |
| 9 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_yaml.svg" width="18" height="18" alt=""> YAML | 15247 | 5.61% |
| 10 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xml.svg" width="18" height="18" alt=""> XML | 13887 | 5.11% |
| 11 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Gemfile.lock | 9824 | 3.61% |
| 12 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Git Attributes | 2604 | 0.96% |
| 13 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xorg.svg" width="18" height="18" alt=""> XCompose | 2575 | 0.95% |
| 14 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Ignore List | 1793 | 0.66% |
| 15 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_vim.svg" width="18" height="18" alt=""> Vim Script | 1575 | 0.58% |
| 16 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_dotenv.svg" width="18" height="18" alt=""> Dotenv | 21 | 0.01% |

## サブモジュール込み

![サブモジュール込みの使用言語の割合](languages-with-submodules.svg)

| 順位 | 言語 | バイト数 | 割合 |
| ---: | :--- | ---: | ---: |
| 1 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_glsl.svg" width="18" height="18" alt=""> GLSL | 301322 | 36.02% |
| 2 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shell.svg" width="18" height="18" alt=""> Shell | 218737 | 26.15% |
| 3 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_lua.svg" width="18" height="18" alt=""> Lua | 85742 | 10.25% |
| 4 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Ruby | 51368 | 6.14% |
| 5 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ini.svg" width="18" height="18" alt=""> INI | 26301 | 3.14% |
| 6 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_go.svg" width="18" height="18" alt=""> Go Template | 24770 | 2.96% |
| 7 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_toml.svg" width="18" height="18" alt=""> TOML | 22592 | 2.70% |
| 8 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_json.svg" width="18" height="18" alt=""> JSON | 21819 | 2.61% |
| 9 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_shaderslang.svg" width="18" height="18" alt=""> Slang | 18966 | 2.27% |
| 10 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_markdown.svg" width="18" height="18" alt=""> Markdown | 17395 | 2.08% |
| 11 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_yaml.svg" width="18" height="18" alt=""> YAML | 15247 | 1.82% |
| 12 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xml.svg" width="18" height="18" alt=""> XML | 13887 | 1.66% |
| 13 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_ruby.svg" width="18" height="18" alt=""> Gemfile.lock | 9824 | 1.17% |
| 14 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Git Attributes | 2604 | 0.31% |
| 15 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_xorg.svg" width="18" height="18" alt=""> XCompose | 2575 | 0.31% |
| 16 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_git.svg" width="18" height="18" alt=""> Ignore List | 1793 | 0.21% |
| 17 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_vim.svg" width="18" height="18" alt=""> Vim Script | 1575 | 0.19% |
| 18 | <img src="https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons/file_type_dotenv.svg" width="18" height="18" alt=""> Dotenv | 21 | 0.00% |

言語アイコン：[VSCode Icons](https://github.com/vscode-icons/vscode-icons)．
