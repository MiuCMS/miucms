<style>
    #think_page_trace {
        position: fixed;
        z-index: 999999;
        bottom: 16px;
        left: 50%;
        width: min(calc(100% - 32px), 1080px);
        transform: translateX(-50%);
        color: #172438;
        font: 14px/1.5 system-ui, "Microsoft YaHei", sans-serif;
        text-align: left;
        pointer-events: none;
    }
    #think_page_trace [hidden] {
        display: none !important;
    }
    #think_page_trace_tab {
        overflow: hidden;
        max-height: min(70vh, 460px);
        display: flex;
        flex-direction: column;
        border: 1px solid #dce4ef;
        border-radius: 14px;
        background: #fff;
        pointer-events: auto;
    }
    #think_page_trace header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        gap: 12px;
        padding: 12px 16px;
        background: #f4f6fa;
    }
    #think_page_trace header h2 {
        margin: 0;
        color: #172438;
        font: 650 16px/1.4 system-ui, "Microsoft YaHei", sans-serif;
    }
    #think_page_trace button {
        box-sizing: border-box;
        min-height: 36px;
        padding: 6px 12px;
        border: 1px solid transparent;
        border-radius: 7px;
        background: transparent;
        color: #395682;
        font: inherit;
        cursor: pointer;
    }
    #think_page_trace button:focus-visible {
        outline: 2px solid #2859a0;
        outline-offset: -2px;
    }
    #think_page_trace #think_page_trace_open {
        display: block;
        margin-left: auto;
        border-color: #dce4ef;
        background: #fff;
        color: #254b86;
        font-weight: 600;
        pointer-events: auto;
    }
    #think_page_trace #think_page_trace_open:hover,
    #think_page_trace button:hover,
    #think_page_trace button[aria-pressed="true"] {
        background: #edf2fb;
    }
    #think_page_trace_tab_tit {
        display: flex;
        gap: 4px;
        overflow: auto;
        padding: 8px 12px;
        border-bottom: 1px solid #e1e8f0;
    }
    #think_page_trace_tab_tit button {
        flex: 0 0 auto;
    }
    #think_page_trace_tab_cont {
        min-height: 0;
        overflow: auto;
    }
    #think_page_trace_tab_cont ol {
        margin: 0;
        padding: 0;
        list-style: none;
    }
    #think_page_trace_tab_cont li {
        padding: 10px 16px;
        border-bottom: 1px solid #e1e8f0;
        white-space: pre-wrap;
        overflow-wrap: anywhere;
        font: 13px/1.6 Consolas, "SFMono-Regular", monospace;
    }
</style>
<aside id="think_page_trace" aria-label="页面调试">
    <button id="think_page_trace_open" type="button" aria-controls="think_page_trace_tab" aria-expanded="false">页面调试<?php if (isset($runtime)) { ?> · <?php echo number_format((float) $runtime, 4); ?> s<?php } ?></button>
    <section id="think_page_trace_tab" aria-labelledby="think_page_trace_title" hidden>
        <header>
            <h2 id="think_page_trace_title">页面调试</h2>
            <button id="think_page_trace_close" type="button">关闭</button>
        </header>
        <nav id="think_page_trace_tab_tit" aria-label="调试信息分类">
            <?php foreach ($trace as $key => $value) { ?>
            <button type="button" aria-pressed="false"><?php echo htmlspecialchars((string) $key, ENT_QUOTES, 'UTF-8'); ?></button>
            <?php } ?>
        </nav>
        <div id="think_page_trace_tab_cont">
            <?php foreach ($trace as $info) { ?>
            <div hidden>
                <ol>
                    <?php foreach ((array) $info as $key => $value) { ?>
                        <?php if ($value !== '') { ?>
                        <li><?php echo htmlspecialchars((is_numeric($key) ? '' : $key . ' · ') . print_r($value, true), ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); ?></li>
                        <?php } ?>
                    <?php } ?>
                </ol>
            </div>
            <?php } ?>
        </div>
    </section>
</aside>
<script>
    (function () {
        var open = document.getElementById('think_page_trace_open');
        var close = document.getElementById('think_page_trace_close');
        var panel = document.getElementById('think_page_trace_tab');
        var tabs = document.getElementById('think_page_trace_tab_tit').children;
        var contents = document.getElementById('think_page_trace_tab_cont').children;
        var saved = document.cookie.match(/(?:^|;\s*)thinkphp_show_page_trace=(\d+)\|(\d+)/);
        var expanded = saved && saved[1] === '1';
        var current = saved && contents[Number(saved[2])] ? Number(saved[2]) : 0;

        function displayPanel() {
            panel.hidden = !expanded;
            open.hidden = !!expanded;
            open.setAttribute('aria-expanded', expanded ? 'true' : 'false');
        }
        function displayTab() {
            for (var index = 0; index < tabs.length; index++) {
                tabs[index].setAttribute('aria-pressed', index === current ? 'true' : 'false');
                contents[index].hidden = index !== current;
            }
        }
        function saveState() {
            document.cookie = 'thinkphp_show_page_trace=' + (expanded ? '1' : '0') + '|' + current;
        }
        open.addEventListener('click', function () {
            expanded = true;
            displayPanel();
            close.focus();
            saveState();
        });
        close.addEventListener('click', function () {
            expanded = false;
            displayPanel();
            open.focus();
            saveState();
        });
        Array.prototype.forEach.call(tabs, function (tab, index) {
            tab.addEventListener('click', function () {
                current = index;
                displayTab();
                saveState();
            });
        });

        displayTab();
        displayPanel();
    })();
</script>
