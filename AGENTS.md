# DayPin 开发约定

- 原生 Swift/AppKit，兼容目标 macOS 26；不使用私有 API。
- 日期运算按 Calendar 自然日，不以秒数除以 86400。
- 所有事件离线存储于用户 Application Support，严禁上传。
- 每个模块保持清晰边界；界面按钮必须有真实动作。
- 可用 `swiftc` 直接编译时优先验证；缺少 Xcode 的限制需如实记录。
- 不提交用户数据、构建产物、凭证或未经授权素材。
- 费用为零；签名限 ad-hoc，不声称已公证。
