// Clash Verge Rev 扩展脚本：反重力（Google Antigravity）专属独立分流
function main(config, profileName) {
  // 1. 获取所有节点名称
  const allProxies = (config.proxies || []).map(p => p.name);
  
  // 过滤掉提示性的信息节点（如到期时间、剩余流量等不可用节点）
  const validProxies = allProxies.filter(name => !/到期|重置|获取|流量|剩余|官网|套餐/i.test(name));

  // 2. 提取已有策略组名称（如 Proxies, HK, US 等）
  const existingGroups = (config['proxy-groups'] || []).map(g => g.name);

  // 3. 构建专属策略组：🤖 反重力专属
  const antigravityGroupName = "🤖 反重力专属";
  const antigravityGroup = {
    name: antigravityGroupName,
    type: "select",
    proxies: [
      "DIRECT",
      ...existingGroups.filter(name => name !== antigravityGroupName),
      ...validProxies
    ]
  };

  // 避免重复并置顶到策略组首位
  config['proxy-groups'] = config['proxy-groups'] || [];
  config['proxy-groups'] = config['proxy-groups'].filter(g => g.name !== antigravityGroupName);
  config['proxy-groups'].unshift(antigravityGroup);

  // 4. 精准规则分流：【进程级分流】+【域名级分流】
  // - 进程分流：保证 Antigravity 客户端及其子进程流量 100% 走专属节点，普通浏览器完全不受影响！
  // - 域名分流：针对 Antigravity 专有域名及 Gemini 核心模型调用接口
  const antigravityRules = [
    // 进程级精准拦截（Mihomo/Clash.Meta 特性）
    `PROCESS-NAME,Antigravity.exe,${antigravityGroupName}`,
    `PROCESS-NAME,antigravity-tools.exe,${antigravityGroupName}`,
    `PROCESS-NAME,webm_encoder.exe,${antigravityGroupName}`,

    // 反重力专属域名与认证
    `DOMAIN,antigravity.google,${antigravityGroupName}`,
    `DOMAIN-SUFFIX,antigravity.google,${antigravityGroupName}`,
    `DOMAIN-KEYWORD,antigravity,${antigravityGroupName}`,

    // Google 生成式 AI / Gemini 模型调用 API 与 Cloud Code 接口
    `DOMAIN-SUFFIX,generativelanguage.googleapis.com,${antigravityGroupName}`,
    `DOMAIN-SUFFIX,alkalimakersuite-pa.googleapis.com,${antigravityGroupName}`,
    `DOMAIN-SUFFIX,cloudcode-pa.googleapis.com,${antigravityGroupName}`,
    `DOMAIN-SUFFIX,developerprofiles.googleapis.com,${antigravityGroupName}`
  ];

  config.rules = config.rules || [];
  config.rules.unshift(...antigravityRules);

  return config;
}
