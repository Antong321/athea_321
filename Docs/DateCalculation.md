# 日期计算规则

日期按当前系统 Gregorian Calendar 的自然日计算，先将 Date 归一到日历日，再使用 `dateComponents([.day], from:to:)`。未来目标显示“还有 N 天”，过去显示“已过去 N 天”，当天为“今天”。不使用固定 86400 秒换算。当前 MVP 暂不支持农历与重复规则。
