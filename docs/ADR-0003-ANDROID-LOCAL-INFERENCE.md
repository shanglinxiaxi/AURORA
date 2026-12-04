# ADR-0003: 首个 Android 本地文本推理引擎

- 状态：已决定，待真实设备验证
- 日期：2026-12-04
- 范围：AURORA Android 首个本地文本 LLM 运行时，不限制未来其他平台的运行时选择

## 决策

首个 Android 文本模型适配器采用 **Google LiteRT-LM Kotlin API**。Flutter 继续作为跨平台 UI 与业务层；推理通过平台接口下沉到 Android 原生层。Dart 层只依赖统一的 `InferenceRuntime` 契约，不把 LiteRT-LM 类型泄漏到业务模块。

## 选择依据

1. LiteRT-LM 官方 Kotlin API 标注为 Stable，Android 可通过 Google Maven 预编译依赖接入；模型以独立的 `.litertlm` 文件加载，模型不应打入 APK。
2. 官方 Kotlin API 支持 CPU/GPU 后端；GPU 需要设备侧原生库能力，首版必须保留 CPU 路径作为兼容基线。
3. LiteRT-LM 也提供 JVM Kotlin API，Swift API 仍处于 Early Preview，Flutter API 为 Community 状态。因此这不是“所有平台同一套运行时”的承诺；其他平台使用独立适配器。
4. ExecuTorch Android AAR 可提供 XNNPACK 等后端，但官方文档提示 Java/Kotlin Module/task API 处于实验状态；稳定性要求更高时建议使用 C++ API。
5. llama.cpp Android arm64 NDK/GGUF 路径成熟，保留为 GGUF 模型兼容与性能对照候选，不在首个适配器阶段同时引入两套 native engine。

## 关键约束

- 不在 APK 或 Git 仓库中捆绑数百 MB 至数 GB 的模型文件。
- 模型由用户明确导入或明确授权下载；下载完成后支持完全离线推理。
- 模型导入时校验 SHA-256、文件大小、格式、模型 ID、许可信息；校验失败不得加载。
- 首版先 CPU，GPU 作为可选能力；GPU 初始化失败必须回退 CPU，不得伪报 GPU 已启用。
- 引擎初始化和生成均在后台线程执行；不得阻塞 UI。
- 以设备实际可用内存为准，预留系统与应用内存，不将“6GB RAM”直接等同于模型可用内存。
- 运行时状态必须区分 bridge installed、engine available、model loaded、inference ready。
- 任何网络调用均需显式授权；本地推理默认不访问网络。

## 验收门槛

1. Android 8.0+ 构建兼容性通过。
2. 没有模型、损坏模型、许可未确认、内存不足时，给出可理解错误且不崩溃。
3. 导入模型后断网，仍能完成多轮文本生成。
4. 验证冷启动加载时间、首 token 延迟、生成速度、峰值内存、持续运行温升与电量。
5. 至少在一台 6GB RAM 设备上完成真实测试；CI 通过不能替代真机推理验收。
6. 测试 CPU 基线，再独立验证 GPU；记录失败原因和实际使用后端。

## 不在本阶段承诺

- 不宣称已经接入真实模型或完成端侧推理。
- 不承诺某个模型一定适合所有 6GB 设备。
- 不把 LiteRT-LM 作为 iOS/Web 的强制运行时。
