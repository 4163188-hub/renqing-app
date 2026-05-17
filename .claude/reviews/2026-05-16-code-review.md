# Code Review: 人情往来 App — 全面代码审核

**审核日期**: 2026-05-16
**审核类型**: Local Review (全量)
**决策**: **APPROVE** (无 CRITICAL/HIGH 问题)

## 概要

整体代码质量高，遵循了 Flutter + Riverpod + Repository Pattern 的最佳实践。所有文件均控制在合理长度内，不可变模式使用恰当，错误处理覆盖全面。25 个测试全部通过，静态分析零问题。

## 发现问题

### CRITICAL
无

### HIGH
无

### MEDIUM

#### 1. [gift_repository.dart:75-83] 统计查询使用字符串插值而非参数化占位符

`getYearlyTotals()`, `getTotalsByPerson()`, `getTotalsByOccasion()` 三个方法在 raw SQL 中使用 `${GiftDirection.sent.index}` 字符串插值。虽然插入的是硬编码枚举值 (0/1) 而非用户输入，实际不存在注入风险，但参数化查询是最佳实践，建议改进：

```dart
// 当前
SUM(CASE WHEN direction = ${GiftDirection.sent.index} THEN amount ELSE 0 END) as sent

// 建议
SUM(CASE WHEN direction = ? THEN amount ELSE 0 END) as sent
```
传参: `[GiftDirection.sent.index, GiftDirection.received.index]`

**影响**: 低风险 — 插值值为硬编码整数，无用户可控输入

#### 2. [settings_screen.dart:79-108] TextEditingController 未释放导致内存泄漏

`_showAddOccasionDialog` 方法中创建的 `TextEditingController` 在对话框关闭后未被 dispose。每次打开"添加自定义事由"对话框都会泄漏一个 controller。

**修复建议**: 将对话框提取为独立的 `StatefulWidget`，在 `dispose()` 中释放 controller；或使用 `showDialog` 的返回值（`Navigator.pop` 结果）后在外部 dispose。

### LOW

#### 3. [home_screen.dart:151] `gift.id!` 空断言

`_confirmDelete` 方法中对 `gift.id!` 使用了非空断言。虽然列表中的 gift 都来自数据库查询（必有 id），但防御性编码建议加 null 检查：

```dart
final id = gift.id;
if (id == null) return;
await repo.delete(id);
```

#### 4. [home_screen.dart:156] 异常消息直接展示给用户

多处 SnackBar 展示原始异常消息（`'删除失败: $e'`, `'保存失败: $e'`, `'导出失败: $e'`）。纯离线应用风险较低，但生产环境建议记录详细错误日志、只向用户展示友好提示。

#### 5. [statistics_screen.dart:236 + settings_screen.dart] 颜色硬编码

`statistics_screen.dart:236` 中净额为负数时使用了硬编码 `const Color(0xFFFF9500)`。建议提取为 `AppTheme` 语义 Token（如 `netNegativeColor`），保持主题一致性。

#### 6. _ViewPill 与 _FilterPill 代码重复

[statistics_screen.dart:294-331] 的 `_ViewPill` 和 [filter_bar.dart:44-82] 的 `_FilterPill` 实现几乎相同。后续可考虑提取为共享的 `ChoicePill` 组件。当前遵循 YAGNI 原则，暂不强制修复。

## 验证结果

| 检查项 | 结果 |
|--------|------|
| 静态分析 (`flutter analyze`) | **Pass** — No issues found |
| 单元测试 (`flutter test`) | **Pass** — 25/25 passed |
| 构建 (`flutter build`) | 未执行 (离线项目无 CI 配置) |

## 安全审查

| 检查项 | 状态 | 说明 |
|--------|------|------|
| 硬编码密钥 | ✅ PASS | 无任何密钥/凭证 |
| SQL 注入 | ✅ PASS | 用户输入均使用参数化占位符 `?` |
| XSS | N/A | 纯离线本地应用 |
| CSRF | N/A | 无网络通信 |
| 敏感数据暴露 | ✅ PASS | 错误信息仅含异常消息，本地应用无泄露风险 |
| 依赖安全 | N/A | 纯离线应用 |
| 输入验证 | ✅ PASS | GiftForm 对金额/姓名/事由均有验证 |

## 代码质量总结

| 维度 | 评价 |
|------|------|
| **文件结构** | ✅ 全部文件 ≤333 行，符合 <800 行标准 |
| **函数长度** | ✅ 所有方法均 <50 行 |
| **嵌套层级** | ✅ 无超过 4 层嵌套 |
| **不可变性** | ✅ Gift 模型不可变，StateNotifier 使用展开运算符创建新列表 |
| **错误处理** | ✅ async 操作均有 try/catch 且检查 `context.mounted` |
| **命名规范** | ✅ 遵循 Dart 命名约定 |
| **测试覆盖** | ✅ 25 个测试覆盖 model/repository/provider/widget/integration 各层 |

## 审核的 15 个源文件

| 文件 | 行数 | 状态 |
|------|------|------|
| lib/models/gift.dart | 84 | ✅ |
| lib/repositories/database_helper.dart | 58 | ✅ |
| lib/repositories/gift_repository.dart | 112 | ✅ |
| lib/providers/database_provider.dart | 6 | ✅ |
| lib/providers/repository_provider.dart | 8 | ✅ |
| lib/providers/gift_provider.dart | 17 | ✅ |
| lib/providers/statistics_provider.dart | 31 | ✅ |
| lib/providers/occasion_provider.dart | 24 | ✅ |
| lib/services/export_service.dart | 30 | ✅ |
| lib/constants/app_theme.dart | 161 | ✅ |
| lib/constants/occasions.dart | 10 | ✅ |
| lib/main.dart | 12 | ✅ |
| lib/app.dart | 63 | ✅ |
| lib/screens/home_screen.dart | 167 | ✅ |
| lib/screens/add_edit_screen.dart | 70 | ✅ |
| lib/screens/statistics_screen.dart | 333 | ✅ |
| lib/screens/settings_screen.dart | 172 | ✅ |
| lib/widgets/gift_card.dart | 110 | ✅ |
| lib/widgets/empty_state.dart | 62 | ✅ |
| lib/widgets/filter_bar.dart | 82 | ✅ |
| lib/widgets/search_input.dart | 68 | ✅ |
| lib/widgets/gift_form.dart | 298 | ✅ |

## 建议后续动作

1. 修复 `settings_screen.dart` 中 `TextEditingController` 的内存泄漏（MEDIUM）
2. 将统计查询中的字符串插值改为参数化占位符（MEDIUM）
3. 为 `gift.id!` 添加 null 安全检查（LOW）
4. 将硬编码颜色提取为 AppTheme Token（LOW）
