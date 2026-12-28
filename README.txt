RetroKit 静态启动哈希网站
==========================
本目录仅需 index.html、key.json 与可选的更新脚本，不需要小服务器、Python后台、数据库或任何常驻程序。

当前公网地址
网站：https://mist-retrobns.github.io/RetroKit-KeyGate/
校验数据：https://mist-retrobns.github.io/RetroKit-KeyGate/key.json
仓库：https://github.com/MIST-RetroBNS/RetroKit-KeyGate
客户端 R38 的 key_site.txt 已写入以上 key.json 公网地址。

公开内容不包含明文秘钥
key.json 只保存：
- v=2 格式版本
- alg=PBKDF2-HMAC-SHA256
- iterations=600000 高迭代
- salt 随机16字节盐（每次轮换重新生成）
- hash 派生出的32字节单向摘要
- updated 更新时间
网页也只显示这些元数据，不显示秘钥、没有复制秘钥按钮。
客户端在本地用你输入的秘钥+网站随机盐做PBKDF2，再与网站摘要常量时间比较。

轮换任意位数字秘钥
1. 在安装 GitHub CLI 并登录的机器上运行：
   .\更新GitHub秘钥哈希.ps1 -Key 48279306
2. 脚本只在内存中用你的纯数字秘钥（1位及以上、长度不限）计算新盐+PBKDF2摘要，写入 key.json并用 gh 更新公开仓库；不会保存或上传明文key.txt。
3. GitHub Pages 重新发布后，新秘钥生效，旧秘钥失效。
也可本地生成 key.json 后，在 GitHub 网页直接上传覆盖。
客户端每次启动都重新联网读取 key.json，无通过状态缓存。

重要安全边界
这是哈希校验，不是“可逆加密”。网站不公开明文，但静态网站的任何校验数据都可被下载并离线穷举。
纯数字长度不限，但位数越少组合越少；例如4位只有10000种可能。PBKDF2 600000次能增加穷举成本，不能让短口令变强；请使用更长随机数字并私下分发。若要求在线限速防暴力猜测，则必须有服务端，而当前按要求采用纯静态网站。

R3.0加固：key.json 与 latest.json 均由独立离线RSA-3072私钥签名，客户端内置公钥验签并保存release_id/generation拒绝回滚。轮换脚本改为调用 ..\ReleasePublisher\publish.py rotate-key --upload，秘钥隐藏输入，不再接受明文命令行参数。私钥 release_private.pem 和口令绝不放入客户端或公开网站。
