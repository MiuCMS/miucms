<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>跳转提示</title>
    <style>
        body {
            box-sizing: border-box;
            min-height: 100vh;
            min-height: 100svh;
            display: grid;
            place-items: center;
            margin: 0;
            padding: 20px;
            background: #f4f6fa;
            color: #172438;
            font-family: system-ui, "Microsoft YaHei", sans-serif;
        }
        main {
            box-sizing: border-box;
            width: min(100%, 500px);
            padding: clamp(24px, 6vw, 44px);
            border: 1px solid #dce4ef;
            border-radius: 14px;
            background: #fff;
            text-align: center;
            overflow-wrap: anywhere;
        }
        h1 {
            margin: 0;
            font-size: clamp(22px, 4vw, 28px);
            font-weight: 650;
            line-height: 1.4;
        }
        .jump-countdown {
            margin: 12px 0 28px;
            color: #536176;
            line-height: 1.6;
            font-variant-numeric: tabular-nums;
        }
        .jump-link {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-height: 44px;
            padding: 0 18px;
            border-radius: 8px;
            background: #2859a0;
            color: #fff;
            font-weight: 600;
            text-decoration: none;
        }
        .jump-link:hover {
            background: #214b88;
        }
        .jump-link:focus-visible {
            outline: 2px solid #2859a0;
            outline-offset: 3px;
        }
    </style>
</head>
<body>
    <main aria-labelledby="jump-title">
        <h1 id="jump-title"><?php echo htmlspecialchars(strip_tags((string) $msg) ?: ((int) $code === 1 ? '操作成功' : '操作失败'), ENT_QUOTES, 'UTF-8'); ?></h1>
        <p class="jump-countdown">将在 <b id="wait"><?php echo max(0, (int) $wait); ?></b> 秒后自动跳转。</p>
        <a class="jump-link" id="href" href="<?php echo htmlspecialchars((string) $url, ENT_QUOTES, 'UTF-8'); ?>">立即跳转</a>
    </main>
    <script>
        (function () {
            var wait = document.getElementById('wait');
            var href = document.getElementById('href').href;
            var remaining = Number(wait.textContent);
            var interval = setInterval(function () {
                remaining = Math.max(0, remaining - 1);
                wait.textContent = remaining;
                if (remaining === 0) {
                    clearInterval(interval);
                    location.href = href;
                }
            }, 1000);
        })();
    </script>
</body>
</html>
