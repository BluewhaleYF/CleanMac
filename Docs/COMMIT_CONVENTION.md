# Git 提交规范

本规范适用于 CleanMac 仓库的所有新提交，自本文档加入仓库之日起生效；此前的历史提交不追溯。提交信息必须同时遵循 [Gitmoji](https://gitmoji.dev/) 与 [Conventional Commits](https://www.conventionalcommits.org/zh-hans/v1.0.0/)：**标题使用中文，正文使用中英双语**。

## 提交信息格式

```text
<gitmoji> <type>(<scope>): <中文标题>

中文：
<中文正文>

English:
<English body>
```

### 标题

- 必须以一个 Gitmoji 表情符号开头，后接一个空格；使用 Unicode 表情，不写 `:memo:` 这类短代码。
- `type` 必须使用 Conventional Commits 类型的小写英文名称。
- `scope` 可选，使用小写英文短词，例如 `readme`、`permissions`、`progress`；改动涉及多个范围时可以省略。
- 冒号后是中文标题，保持单行、简洁明确，结尾不加句号。必要的产品名或缩写（如 CleanMac、README、Git）可以保留英文。
- 破坏性变更在 `type` 后加 `!`，并在正文写明 `BREAKING CHANGE:`。

允许的 `type`：

| type | 含义 | 常用 Gitmoji |
| --- | --- | --- |
| `feat` | 新功能 | ✨ |
| `fix` | 修复问题 | 🐛 |
| `docs` | 文档变更 | 📝 |
| `style` | 不影响行为的样式或格式调整 | 💄 |
| `refactor` | 重构 | ♻️ |
| `perf` | 性能优化 | ⚡️ |
| `test` | 测试 | ✅ |
| `build` | 构建系统或依赖 | 📦️ |
| `ci` | CI 配置 | 👷 |
| `chore` | 其他杂项 | 🔧 |
| `revert` | 回滚 | ⏪️ |

### 正文

- 正文为必填项，不能为空。
- 必须包含中文和英文两部分：先写 `中文：`，再写 `English:`；两种语言表达同一组变更内容。
- 正文说明“改了什么”和“为什么”，不要只重复标题。可以使用 `-` 列表。
- 不符合以上格式的提交需修改后才可合并。

## 示例

```text
📝 docs: 重写 README 并新增 Git 提交规范

中文：
将 README 精简为项目介绍、下载与软件要求、使用方法三部分，显著标注项目完全由 AI 开发，并在 Docs 下新增本规范文档。

English:
Simplify the README into overview, download and requirements, and usage sections, prominently note that the project is entirely developed by AI, and add this convention under Docs.
```

## 提交前检查

- [ ] 标题以 Gitmoji 开头，并符合 Conventional Commits 的 `<type>(<scope>):` 结构
- [ ] 标题为中文，结尾没有句号
- [ ] 正文包含中文和 English 两部分，内容对应
- [ ] 有破坏性变更时，`type` 后带 `!`，正文写明 `BREAKING CHANGE:`
