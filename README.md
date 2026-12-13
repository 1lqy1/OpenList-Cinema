# OpenList Cinema
个人单账户视频播放器。通过 Cloudflare Dashboard 手动部署，无需 CLI。

1. Workers & Pages → 创建 Worker，进入编辑代码，替换为 worker.js 全部内容并部署。
2. 在 D1 创建数据库 cinema-history，在 Console 执行 schema.sql。
3. 在 Worker Settings → Bindings 添加 D1 database，变量名 DB，选择刚创建的数据库。
4. 在 Settings → Variables and Secrets 配置：
   - OPENLIST_URL：HTTPS OpenList 地址（不带 /api）
   - OPENLIST_TOKEN：OpenList 只读专用账户 token（Secret）
   - OPENLIST_ROOT：仅授权的视频目录，例如 /Movies；默认为 /，建议明确设置
   - APP_USER：自定义网站用户名（ASCII）
   - APP_PASSWORD：强随机密码（ASCII，Secret）
5. 打开 Worker HTTPS 地址，输入网站账号密码。不同设备使用同一账号共享历史。

视频由浏览器直连 OpenList 返回的 raw_url，Worker 不代理视频。链接必须能被浏览器访问，不需要额外请求头，并支持 Range 才能可靠拖动。仅用于有权访问的媒体。MP4/H.264/AAC 兼容性最佳，MKV/HEVC/HLS 取决于浏览器；本版本不转码，支持 HLS.js 和外挂字幕。链接可能过期，重新打开视频可刷新。历史每约 15 秒及暂停时保存，退出时尽力保存，非实时跨设备同步。单账户设计，不提供多用户隔离。请勿将管理账户 token 用于该项目。

## V2 新功能
- HLS：使用固定版本 HLS.js 1.7.4 CDN，支持 m3u8，必要时回退浏览器原生 HLS。清单、分片和密钥须支持 HTTPS、CORS 和浏览器直接访问。
- 字幕：同目录同名或语言后缀自动匹配，也可手动选择同目录字幕或导入本地文件。支持 UTF-8 SRT/VTT/ASS/SSA，ASS/SSA 仅保留文本和时间轴，不保留特效。每份最多 2MB。
- 如果字幕 raw_url 指向其他可信网盘域名，在 Worker 增加 SUBTITLE_ORIGINS 文本变量，填 HTTPS origin（例如 https://storage.example.com），多个用逗号分隔。仅允许明确配置的源，不跟随重定向；其他情况可本地导入。
- 连播：按同目录文件名自然排序（EP2 在 EP10 之前），包含分页文件，上一集/下一集和自动连播开关。最后一集停止；不跨目录，不识别特别篇。浏览器可能要求手动点击播放。
- 升级：直接替换并部署 worker.js，原 D1 数据库和绑定不变，无需重新执行 schema.sql。
- 验证：Worker 与生成的前端脚本均通过 Node.js 语法检查；尚未在真实 OpenList 或 Cloudflare 上进行播放联调。
