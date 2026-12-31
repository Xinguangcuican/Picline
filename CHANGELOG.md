## 0.3.7 — 2026-12-31

剪贴板收图的四处漏接全部补上，收绳改为「放下来快、收起来也快」，复制文字不再被当成图片。macOS 0.3.7；Windows 同步到 0.3.0（只同步适用于 Windows 的四项：探头 1 秒、离开 0.2 秒、停留区收窄、重复图确认）。

### 改动：收绳

- **三种场景统一成「指针不在绳子上，就 0.2 秒内收起」。** 原先离开要等 0.5 秒；更慢的是新截图挂上后的 2.5 秒「展示停留」：期间不管指针在不在绳子上，收绳都被压住，再叠上 0.5 秒离开延迟，于是常常要等 3 秒以上，甚至 5 秒。
  - 鼠标到屏幕顶端呼出后挪开：**0.2 秒** 收回（0.5 → 0.2）。
  - 鼠标停在绳子上几秒再挪开：**0.2 秒** 收回；停留期间一直保持。
  - 鼠标在图片上点击、双击或点预览按钮后再挪开：**0.2 秒** 收回。只要指针碰到过绳子，剩下的「展示停留」立即作废，不再等它耗完。
  - 新截图自动探头：从 2.5 秒一路缩到 **1 秒**（2.15 → 1.5 → 1.0，按实际使用手感调），而且到点那一帧立刻收起，不再额外多等 0.5 秒；探头期间指针一碰到绳子，也立刻改由指针决定。
  - 菜单栏新增顶层选项「**安静挂图**」：勾上后新图挂上时不自动探头、不把绳子拉下来，绳子保持收起；原来藏在「放下晾衣绳」子菜单里的「有新内容挂上时」已并入这一项，不再重复。
- **绳子只管「绳子」本身了。** 原先的停留区是整块屏幕宽度、从屏幕顶端一直到卡片底部（约 210 像素高），鼠标挪到旁边的浏览器标签栏或工具栏、根本没在绳子上，也会把绳子按在那里不动。现在只认：菜单栏、绳子那条带子、以及每张卡片外扩 12 像素；旁边和下方的空白不算，指针离开它们就开始 0.2 秒计时。拖图上来时仍按整个接图区域算。

### 修复

- **复制文字偶尔会把绳子叫下来、像挂了图。** 有些办公软件/富文本视图在复制文字时，会顺手把一个 TIFF 图像预览放进剪贴板，位置就在文字表示旁边。收图只查「有没有 TIFF」，于是把这段文字渲染图当成截图挂上了。现在 TIFF 排在最后检查，并且如果同一项里还有文字（纯文本、HTML 或 RTF），而 HTML/RTF 里并没有 `<img>` / `\pict` / `data:image` 这类真正嵌图的标记，就认定它只是文字预览、不挂图，并记一条日志（`Ignored TIFF that only accompanied copied text`）。带独立位图格式（PNG、JPEG、HEIC 等）的、只有 TIFF 的、以及 HTML/RTF 里确实嵌图的（浏览器复制图片）照旧接收。

- **重复内容不再没有声音也没有卡片。** 同一张画面连截两次、同一张图再复制一次，之前按像素去重直接吞掉，不响、不提示、卡片也不多一张，看上去就是「截图没挂上」。现在仍然只留一张卡（同一张图从目录和剪贴板两边进来不会挂两份），但会把绳子放下来并播「Tink」，让你知道这张图到了、已经在绳上。同一次截图的目录和剪贴板两路在 2 秒内先后到达时仍然安静，不会连响两声。
- **更多位图格式能认了。** 剪贴板只认 PNG、TIFF、JPEG、WebP，HEIC、HEIF、GIF、BMP、AVIF 都不认，文件通道的扩展名表却早就有它们。两边现在对齐：五个体裁都补进位图识别，文件后缀表补上 `avif`。
- **轮询不再 0.5 秒才看一次。** 间隔缩到 0.15 秒，空转时只读 `changeCount` 这个整数，不碰剪贴板内容。一轮读到一半又有新图写进来时，原本会整批丢掉；现在先把读到的快照交出去，再在 0.05 秒后立刻补读新的那张（重复的由像素去重合掉），两次快速复制不再只留下第二张。
- **`fileURL` 不再短路位图兜底。** 粘贴板项里带 `fileURL` 但地址解析不成（路径里有未转义空格、不是 URL），或指向的文件根本没有/后缀不是图片时，之前直接当没有，连旁边的位图一起放弃。现在只有「真实存在的非图片文件」（访达复制 PDF 带出的图标）才继续跳过；解析失败或不存在的路径会回退到位图。远程地址（http 等）仍按文件引用跳过。

### 说明

- 新增 6 条剪贴板测试：重复复制会有确认回调、同一次截图两路进来保持安静、轮询能看到连续两次快速复制且停止后不再收、读到一半被替换的那张不丢、GIF/BMP/HEIC/AVIF 等格式都能认、失效或畸形 `fileURL` 回退到位图；另加 3 条盯复制文字带 TIFF 预览不挂图、嵌图标记与纯 TIFF 仍挂；收绳新增 12 条测试（离开 0.2 秒、停留保持、拖动/菜单按住保持、探头 1 秒且到点即收、空绳当帧收、停留区包含菜单栏与绳带和卡片、卡片两旁/卡片间空隙/绳子下方不算）。原「不回访达图标与远程地址」用例改成真实文件并保留远程断言。全量 166 项通过。
- 接收端新回调 `onDuplicate`；`Line.acknowledgeDuplicate()` 负责放绳子与响声。`ClipboardWatcher` 的 `check()` 与 `didReadItems` 供测试直接驱动，不依赖真实剪贴板与睡等。收绳规则抽到 `RetractPolicy` / `KeepZone`（`Sources/Tendedero/Retract.swift`），`tick()` 只负责把当前状态喂给它。

### Windows 0.3.0

- 新图自动探头 1.6 秒 → **1 秒**；指针离开绳子/卡片/绳带后 **0.5 → 0.2 秒** 收起；探头期间指针碰到绳子立即作废。
- 停留区从「整屏宽、顶到绳底 + 24 像素」收窄为顶部绳带与每张卡片外扩 12 像素，卡片旁边与下方空白不再把绳子按住。
- 再次复制同一张图（像素指纹相同）仍只留一张卡，但绳子会放绳与探头 1 秒，不再悄无声息跳过（Windows 端无挂图音效）。
- 新增 6 条单元测试；仅交叉编译，未在 Windows 真机运行。
- 不涉及：剪贴板轮询（Windows 为事件驱动）、位图格式白名单（读 DIB/DIBV5/BITMAP/HDROP/PNG）、fileURL 回退、复制文字附带 TIFF（Windows 无此机制）。

### English

Four gaps in the clipboard intake are closed, retraction is now "down fast, up fast", and copying text no longer reads as a picture. macOS 0.3.7; Windows 0.3.0 syncs the four applicable items (1 s peek, 0.2 s leave delay, keep zone limited to the rope and cards, repeated pictures acknowledged with a 1 s peek).

Retraction: the line now tucks up within **0.2 s** (was 0.5 s) once the pointer is off it — after hovering the top edge and leaving, after resting on the line and leaving, and after clicking or previewing a photo and moving away. A new capture's automatic peek drops from 2.5 s to **1.0 s** (via 2.15 s and 1.5 s while tuning the feel) and ends on the very frame it expires, with no extra 0.5 s grace; touching the line cancels the rest of the peek immediately. The area that counts as "on the line" shrinks from the full width top 210 px band to the menu bar, the rope strip and the cards themselves (12 pt margin), so a pointer parked on a browser toolbar beside the cards no longer holds the line open.

A new top-level menu item **Hang quietly** does the opposite: when ticked, new images hang without the line dropping down. It replaces the old "When something new hangs" item that sat inside the "Bring the line down" submenu.

Text copies: some office suites attach a TIFF rendering of copied rich text. A TIFF that comes with text and whose HTML/RTF carries no `<img>` / `\pict` / `data:image` marker is now treated as that preview and ignored (with a log line). Dedicated bitmap types, TIFF alone and HTML/RTF with an embedded picture are still accepted.

Fifteen test cases were added (166 in total, all passing).

- **Repeating the same picture is no longer silent.** Copying or capturing identical pixels used to be dropped by deduplication with no sound and no card. A single card is still kept — the same shot coming from a watched folder and the clipboard does not hang twice — but the line now comes down and plays the hang sound, unless both channels report the same capture within two seconds.
- **More bitmap formats.** HEIC, HEIF, GIF, BMP and AVIF are read from the pasteboard, matching the file-extension list, which gains `avif`.
- **Faster, lossless polling.** The tick is 0.15 s and only reads `changeCount` when unchanged. A snapshot replaced mid-read is delivered instead of discarded, and the newer content is read again 50 ms later.
- **`fileURL` no longer vetoes the bitmap.** Only an existing non-image file (the Finder icon case) still skips; an unparseable or expired path falls back to the bitmap representation. Remote URLs are still ignored.

Fifteen test cases were added in all (166 in total, all passing).

## 0.3.6 — 2026-12-31

卡片角上的按钮换了位置，长按预览取消。两端一起：macOS 0.3.6，Windows 0.2.9。

### 新增

- **卡片左上角是预览按钮。** 鼠标停在卡片上时出现一个圆形小按钮，里面是一只眼睛；点一下直接打开快速查看，左右方向键照旧能翻整条绳子，不用先选中这张图。
- **按钮悬停有反馈。** 鼠标移到预览按钮或叉号上，按钮会稍微放大、阴影变深变宽，移动上去时能看出是按得到的东西；移开恢复。
- **Windows 同步到 0.2.9。** 卡片左上角同样加了预览按钮（单击直接全屏预览），右上角保留叉号，两个按钮都有悬停放大与更深的阴影。

### 改动

- **叉号挪到右上角。** 原本在左上角，现在和预览按钮一左一右分开，不会再点错。行为没变：应用自己生成的截图点叉进废纸篓，从别处挂上来的图只离开绳子。
- **Mac 取消长按预览。** 按住左键 0.45 秒看大图这一条去掉了，现在有了左上角的小眼睛按钮，不用再等半秒。触控板力触控快速查看、中键标记都保留；`Shift` / `Command` 多选和按住左右拖动换顺序也不受影响。
- **双击打开保留。** 双击卡片仍然用「双击图片打开方式」里设定的应用打开（默认系统关联）；Windows 仍然是双击全屏预览。

### 说明

- 去掉长按之后，按住卡片不动只是一次普通选中，不会在按下途中弹出预览。
- 新增 6 条 Mac 单元测试盯住角标按钮（左上预览、右上叉号、小卡片不互相遮挡、悬停状态归属、按右上角不选中），并将原「长按预览」用例改为「按住不动只是选中」；全量 145 项通过。
- Windows 新增 3 条测试核对按钮命中位置（左上预览、右上取下、中间不是按钮、窄卡片两按钮都在、缩放后命中区跟着走）。Windows 端仍只做交叉编译，未在真机运行。

### English

The card's corner buttons moved, and press-and-hold preview is gone. Both platforms move: macOS 0.3.6, Windows 0.2.9.

The top-left corner is now a preview button — an eye that opens Quick Look in one click, without picking the photo out first; the arrow keys still page through the whole line. Hovering either corner button enlarges it a little and deepens its shadow. The cross that takes a photo down moved from the top left to the top right, so the two buttons sit on opposite corners and are harder to confuse; its behaviour is unchanged.

On the Mac, holding the button for 0.45 s no longer opens Quick Look — the eye button replaces it. Trackpad force click, middle-click Markup, multi-select and sideways drag-reordering all stay. Double click still opens the photo with the chosen app. Windows keeps double-click full screen preview and adds the same corner buttons.

The Mac test suite grows by six cases for the corner buttons and one rewritten case for holding still (145 in total, all passing); Windows adds three hit-test cases and was cross-compiled only.

## 0.3.5 — 2026-12-13

贴着屏幕顶部叫不下来了，这是修这一条：macOS 0.3.5，Windows 未动，仍是 0.2.8。

### 修复

- **绳子叫不下来，或者降一下就缩。** 绳子降下来要过一道「那屏没开调度中心」的检查，这道检查原本只看一件事：Dock 名下有没有一个覆盖 90% 屏幕的窗口。macOS 15.7 上 Dock 平时就常驻一个铺满屏幕的背景窗（图层 20，名字就叫 `Dock`），于是这道检查恒为真——鼠标停到顶部中间毫无反应，菜单栏图标和快捷键能把绳子拉下来，但下一帧就被判定收回，看上去是「降了一点点又缩回去」。
- 判定补上窗口图层：只有图层在 `0…19` 之间（真正打开调度中心时才出现的那批窗口，每块屏一个）才算数。常驻背景窗（图层 20）和壁纸（负图层）一律不算。
- 这一条自 0.3.2 引入，0.3.2–0.3.4 都受影响；Dock 后台窗常驻的机器上，顶部唤出等于完全失效。

### 说明

- 判据是把调度中心打开、关掉各实测采样一次得出的：平时只有图层 20 那个窗，打开时才多出图层 18、每屏一个的无名窗口。
- 新增 7 条单元测试盯住这条规则（常驻窗不算、图层 18/19 算、壁纸不算、细条不算、须整屏、90% 边界、无屏不算），全量 138 项通过。

### English

The line would not come down from the top of the screen on a machine whose Dock keeps a display-sized backdrop window (level 20, named "Dock") — which is what macOS 15.7 does. The "an overview is up" test looked at window size only, so it was true all the time: hovering did nothing, and the menu item and shortcut pulled the line down for a single frame before it was retracted.

The test now also asks for the window level: only windows between levels 0 and 19 count (the ones Mission Control actually adds, one per display). The standing backdrop at level 20 and the wallpaper at a negative level do not. Introduced in 0.3.2; fixed in 0.3.5 for macOS. Windows is unchanged at 0.2.8.

## 0.3.4 — 2026-11-19

绳子上的图可以左右拖着换位置了。两端一起：macOS 0.3.4，Windows 0.2.8。

### 新增

- **按住一张图左右拖，就是把它搬个位置。** 这张跟着指针走，别的图让开，松手定住；顺序记在偏好里，重启还是这个顺序。
  - 选了一组（`Shift` 连选、`Command` 加选）就整组一起搬，组内相对顺序不变。
  - 判据只有一条：**指针还在绳子上就是搬图，拖出绳子才是拖去别的 app**。所以「拖进聊天窗口发出去」一点没变。
- **Windows 同步到 0.2.8。** 同一套规则：在绳子上横拖＝换位置，拖出去才是导出文件。

### 说明

- **拖出去之后，图仍然挂在绳上**，这一点没变，也是想要的：同一张图常常要发给三五个人，或者在聊天窗口和编辑器里各用一次，拖一次就少一张会很难用。图什么时候离开，由你决定 —— 点叉号、右键「取下」，或者拖进文件夹。
- 拖出去的过程中如果在绳子上挪过位置，那张图离开的瞬间顺序会先复原：取走一张不该顺手打乱留下的那些。
- 已经从绳子上拖出去的图，不受影响；这条只改「拖到哪儿」和「拖完留不留」的关系。

### English

Photos on the line can be dragged sideways into another slot: the one under the pointer follows it, the others step aside, and the order is remembered across launches. A picked group travels together, keeping its own order.

There is one rule — while the pointer is still over the line it is moving a photo; only once the pointer leaves is it a drag to another app. Sending a picture to a chat window therefore works exactly as before, and the photo stays on the line afterwards, so the same one can go to several people or into a message and an editor both. The Windows build moves to 0.2.8 with the same rule.

## 0.3.3 — 2026-11-19

图片存哪儿，现在可以自己定了。两端一起：macOS 0.3.3，Windows 0.2.7。

### 新增

- **图片保存位置可以自己选。** 菜单栏 →「图片保存位置」→「选择文件夹…」，以后新挂的图就写到你选的文件夹，可以是工作目录，也可以是外置盘，方便备份、或者给剪辑软件直接读。选「默认文件夹」能改回来。
  - **已经挂在绳子上的图不受影响**：路径不动，照常能拖、能存、能取下。换目录不该把你正在用的东西搬走，所以这一版一条文件都不搬。
  - 选过的位置记在偏好里，重启还在。
  - 外置盘拔了、文件夹被删掉或改了名，这一张退回默认目录存下，图不会挂不上；菜单里的勾选仍然记着你选的那个位置，盘插回来就又生效。
  - 如果开着「接管系统截图位置」，换目录时会先把系统原来的截图设置还原，再指到新目录，不在系统里留一个旧路径。
- **菜单里的「打开截图文件夹」挪进了这个子菜单**，和「默认文件夹」「选择文件夹…」放在一起，跳过去看一眼还是那一下。
- **Windows 同步到 0.2.7。** 托盘右键 →「图片保存位置」→「选择文件夹…」，规则一致：新图进新目录、旧卡片不动、目录不可用时退回默认（`%TEMP%\Picline`）。另外自己指定过文件夹之后，启动时不再清理那个目录里超过一周的文件——那儿可能放着用户自己的东西。

### 改动

- 卡片取下时「这个文件是不是我们自己生成的」判断，同时认默认目录和当前目录。旧图不会因为换了目录就变成「别人的文件」而留在磁盘上。
- Windows 端新增 `src/storage.rs`，图片写到哪个文件夹只有一处答案，不再散落在各个函数里。

### English

Pictures can now be saved wherever you like. The menu's "Picture storage location" submenu picks a folder — a work folder, or an external drive that gets backed up — and new pictures go there from then on. "Default folder" puts it back.

Pictures already on the line are left exactly where they are: the change only affects what comes next, and no file is moved. The choice is remembered across launches. If the drive is unplugged, or the folder is deleted or renamed, the next picture falls back to the default folder instead of failing to hang, and the choice still stands for when the drive comes back. When screenshots are being taken over, the system's own screenshot setting is put back before being pointed at the new folder, so no stale path is left behind.

The Windows build moves to 0.2.7 with the same submenu and the same rules. It also stops sweeping old files out of a folder the user picked, since their own pictures may live there.

## 0.3.2 — 2026-11-11

调度中心里不再乱动，顶部唤出区也收窄到了中间。只动 macOS，Windows 仍是 0.2.6。

### 修复

- **调度中心、应用窗口、启动台里，绳子一律不降。** 在这类界面里把一个窗口拖去另一个桌面，动作本身就是「左键按住 + 指针越过屏幕顶边」，和「拖一张图上来挂」长得一模一样，之前绳子会误降，把本该交给 spaces bar 的松手接走了。现在只要这类界面开着，无论绳子上有没有图、指针在不在顶上，都不下来；已经展开的会当帧收回，并清掉「正在搬运」的残留状态。
  - 判定方式是看 Dock 是否在每块屏幕上都有一个覆盖整屏的窗口。实测调度中心打开时，前台 App、菜单栏归属、space 模式全都不变，只有这一项会变——之前按前台 App 判断的思路是错的。
  - 顺带覆盖了 App Exposé 与启动台，它们走同一个判定。
- **顶部唤出区只留中间 320 像素。** 之前指针停在菜单栏任意位置都会把绳子叫下来，等于跟苹果菜单、编辑／查看／窗口／帮助、控制中心、电池、Wi-Fi、时钟抢地方。现在只有屏幕正中一条 320 像素宽（比刘海略宽）、一个菜单栏高的区域会唤出，左右两端完整还给系统。
  - 拖图接入仍是**全宽**：这一条没收窄，否则把图拖到屏幕右侧就挂不上去了。拖拽本来也不跟菜单栏抢点击。
  - 外接屏没有刘海，也用同一个 320 像素常数，内置屏与外接屏手感一致，不需要两套分支。

### 改动

- **点击抑制的复位仍按整条菜单栏算。** 在顶栏点一下会把绳子收走并标记「别烦我」，这个状态如果在指针离开 320 像素区时不清，点了左边的苹果菜单再往右移，绳子就再也不出来了。所以触发区收窄、抑制范围没收窄。
- 绳子展开之后的「留住区」也没收窄，仍是从绳底到屏幕顶的整屏宽，不会出现「拉下来之后往左移一点就被收走」。

### English

The line now stays away while Mission Control, App Exposé or Launchpad is up. Dragging a window to another desktop is, as far as the pointer is concerned, the same gesture as carrying a picture to the line — a held button crossing the top edge — so the line used to come down and take a drop that belonged to the spaces bar. It now stays put whenever one of those overviews is open, whatever is hanging, and an expanded line retreats on the same frame. The check looks for a Dock-owned window covering a whole screen: the frontmost app, the menu bar owner and the space mode all stay unchanged in Mission Control, so none of them were usable.

The hover zone is now a 320-point strip in the middle of the menu bar, one menu bar tall. Resting the pointer over the Apple menu, the app menus, Control Centre, the battery, Wi-Fi or the clock is left to the system, and the ends of the bar are clickable again. Dragging a picture in still uses the full width, so a picture picked up at the far right of the screen still lands. External displays have no notch and use the same 320-point constant, so both kinds of screen feel alike.

Only the Mac moves in this version; Windows stays at 0.2.6.

## 0.3.1 — 2026-11-06

把图拖到屏幕顶部，绳子会自己下来接住。两端都做了：macOS 0.3.1，Windows 同步到 0.2.6。

### 新增

- **拖进来也算一条收图路。** 之前绳子只能把图往外送：截图、复制、访达里「打开方式 → Picline」这三条路之外，想把一张已经躺在文件夹里的图挂上去，得先绕一圈。现在从访达按住图往屏幕顶上一拖，绳子下来接，松手就挂上。
  - 拖进来时绳子会往下探 60 像素迎一下，落点位置画一个虚线框，告诉你松手会挂在哪；一次拖几张就挂几张，重复的仍然靠像素指纹去掉。
  - 只认文件、TIFF、PNG，拖别的东西绳子不动。
- **接图带只有两个菜单栏那么高。** 从屏幕顶边往下算，约 64 像素（内建刘海屏）/ 50 像素（外接屏）。早先试过 200 像素，结果拖窗口、选文字经过屏幕上方时绳子也会掉下来，比省下的那点距离烦人得多。
- **空绳子不再白下来。** 判定从「左键按着」改成「左键按住 0.25 秒 **且指针真的移动过** 5 像素以上」：手指停在屏幕顶上不动、或者点一下菜单栏，都不算在拖东西；从访达把图拖上来，一路上早就超过这个距离了。
- **Windows 端同步到 0.2.6。** 从资源管理器或桌面按住图片拖到屏幕顶部约 56 像素内，绳子下来接，落点同样画虚线框，松手挂上，一次几张就挂几张；走的是 `DragAcceptFiles` + `WM_DROPFILES`，最后和「挂到 Picline」进同一个收图函数。判定与收回规则和 Mac 一致：要按住且移动过，空绳离开当帧收回。

### 改动

- **空绳离开接图带就收，不再等半秒。** 绳子上没有图、也没有东西正拖过来时，指针一离开接图带，同一帧收回；绳子上有图时仍是 0.5 秒缓冲，免得你只是往下看一眼就被收走。
- **构建脚本**：`scripts/build-picline.sh` 的 debug 分支在 `set -u` 下会因为空数组直接退出，已修（之前只有 release 走过这条路）。

### English

Pictures can now be dragged in. Until this version the line only handed pictures out: a screenshot, a copy, or "Open With → Picline" were the ways in. Drag a picture from Finder up to the top of the screen instead and the line comes down to take it, with a dashed outline showing where it will land. Several at once work; duplicates are still dropped by pixel fingerprint.

The catching strip is two menu bars tall — about 64 points on a built-in display, 50 on an external one. A 200-point strip was tried first and pulled the line down during window drags and text selections.

The empty line stays put more firmly: a press now has to be held for a quarter of a second *and* actually move five points to count as carrying a picture, so resting a finger on the top edge no longer summons it. And once nothing is hanging and nothing is on its way, the line leaves the moment the pointer leaves the strip instead of lingering half a second.

The Windows build moves to 0.2.6 with the same behaviour: hold a picture in Explorer or on the desktop and drag it within about 56 points of the top edge, and the line comes down to take it. It goes through `DragAcceptFiles` and `WM_DROPFILES` and ends in the same intake as the Explorer menu item.

## 0.3.0 — 2026-11-05

会自己发现新版本了，第一次装上也终于知道自己是什么。Windows 同步到 0.2.5。

### 新增

- **检查更新真的去问了。** 之前菜单里那一项只是打开一个网页，等网页告诉你有没有新版 —— 只有「已经怀疑有新版本」的人才会去点。现在应用自己问 GitHub：
  - 启动 20 秒后问一次，之后每 24 小时问一次；有新版就发一条系统通知（「Picline 0.3.1 有新版本了」，点一下打开下载页），同一个版本只提醒一次，不会每次开机都烦。
  - 菜单栏最上面会多出一行「Picline x.y.z 有新版本了」，点它直接去下载页 —— 通知被忽略了也还能找到。
  - 「检查更新…」改成当场问一次并给答案：有新版本就给你「下载 / 以后再说」，已经最新就说已经最新，网络不通也明说。
  - Windows 端同样的逻辑：启动时问一次、之后每 10 分钟看一眼要不要问（实际 24 小时一次），有新版弹托盘气泡，不再需要手动点。
- **第一次装上，绳子会自己下来介绍自己。** 从 0.2.8 起空绳不再贴顶出现，于是新装的人第一分钟什么都看不到 —— 只有一个淡掉的菜单栏图标。现在第一次运行会主动把绳子放下来 9 秒，上面写两行：截图会挂在这里；指针推到屏幕最上面，它就会下来。看过一次就不再打扰。
  - Windows 端一样：首次启动绳子自己下来，空绳上写的那句提示多一行「指针推到屏幕最上面，它就会下来」。

### 改动

- **不再留垃圾。**
  - Windows 拖一张截图出去，之前每拖一次就在 `%TEMP%\Picline\drag` 写一个新 PNG，而且从不清理；同一张拖三次就是三份。现在每张图记住自己那份，重复拖复用同一个文件。
  - 取下卡片就是删掉它 —— 应用自己产生的文件进回收站（Windows）/ 废纸篓（Mac），可以还原；从你自己文件夹挂上来的图不在此列，取下只是离开绳子，文件原地不动。
  - Windows 启动时顺手清掉 `%TEMP%\Picline` 里超过一周的残留（老版本留下的、或者崩溃时没来得及清的）。
- **版本号进位**：Mac 这一版是 0.3.0 而不是 0.2.10 —— 和 Windows 同一条规则，末位满 9 进第二位。Windows 是 0.2.5。

### English

Picline now finds its own updates: twenty seconds after launch and once a day, asking GitHub directly instead of opening a web page and hoping. A newer release arrives as a system notification — once per version, never on every launch — and also as a line at the top of the menu bar menu. The menu's own check now answers on the spot.

The first run introduces itself: the line comes down for nine seconds saying what hangs on it and how to call it back. Without that, a fresh install was a dim menu bar icon and nothing else.

Temp files stop piling up. Windows used to write a new PNG into %TEMP% for every drag of the same screenshot and never remove any of them; each card now remembers its copy. Taking a card down recycles the files this app made for it — and only those; a picture hung from your own folder stays where it is.

## 0.2.9 — 2026-11-04

Windows 端补齐了六件事；macOS 端代码未改。基于 0.2.8。

### Windows

- **双击预览可以左右翻页了。** 之前看完一张要关掉再双击下一张，连看三张就是六次点击。现在预览窗里 `←` `→` 翻上一张 / 下一张，`Home` / `End` 跳到两头，标题写成「3 / 7 · 文件名 · 2560 × 1440」；`Esc`、空格或点一下收起。
  - 预览窗现在会自己拿焦点，否则根本收不到按键；关掉时把焦点还给原来那个窗口，不会把你切换到别的程序去。
  - 翻页时不复制像素：窗口只留当前这一张，翻到下一张是向绳子要，否则十二张 4K 图一次复制进来就是几百 MB。
- **空绳子时托盘图标会变淡。** 和 Mac 菜单栏那个一样。绳子上没有图时换成半透明的一版（深浅两套各一份），挂上图或取空时当场换，不用重启。
- **开机自启。** 托盘菜单里一个勾，写 `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` 一个值；取消勾选就删掉它。不装服务、不要管理员权限、不动别的键。
- **检查更新。** 托盘点「检查更新…」，后台问 GitHub 最新的 release，有新版就问你打不打开下载页；已经最新就直说。版本按数字比大小，所以 `0.2.0` 排在 `0.1.9` 后面而不是前面。整件事在后台线程做，不会让绳子卡住。
  - 比的是 **Windows 自己的版本号**：发布标签是 macOS 的（`v0.2.9`），直接拿它比会得出「有新版本 0.2.9」这种荒唐结论。所以从文件名 `Picline-<版本>-win-x64.exe` 里读 Windows 版本；最新一次发布里如果没有 Windows 包，就直说没有，而不是拿两个不相干的数字比大小。
- **标记。** 卡片右键「标记」（和 Mac 用同一个词），用系统自带的画图打开原文件 —— 它是 Windows 上少数几个会直接存回原文件的编辑器。保存后卡片会跟着变：每半秒看一次文件时间，改了就重新读一遍。卡片的身份不变，还是同一个位置、同一个选中状态，因为对你来说这就是同一张图被改过。
- **WebP / HEIC / AVIF 也能挂了。** 之前只认 GDI+ 认识的格式，从网页复制来的 WebP、从 iPhone 传过来的 HEIC 都挂不上。现在 GDI+ 失败之后走系统的 WIC，用这台机器上已经装好的解码器 —— 不打包新的解码器，也不再大几百 KB。
  - HEIC 需要系统里装了「HEIF 图像扩展」（多数机器第一次遇到 HEIC 时会提示安装）；没装就还是失败，但不会崩。

### 版本号

Windows 端每改一版，版本号末位加一；满 9 进第二位，所以 `0.1.9` 之后是 `0.2.0`，永远不会出现 `0.1.13` 这种两位数。

按这个数法，Windows 从 `0.1.0` 起已经发过 14 版，这一版是第 15 版，所以是 **0.2.4**。早先那几个两位数的版号照同一规则顺延：`0.1.10`→`0.2.0`、`0.1.11`→`0.2.1`、`0.1.12`→`0.2.2`、`0.1.13`→`0.2.3`；`0.1.0`–`0.1.9` 不变。

### English

The Windows build caught up on six things; the macOS code is unchanged. Double click no longer dead-ends: the preview takes the arrow keys, shows "3 / 7" and gives focus back on the way out. The tray icon fades when the line is empty. Launch at login is one tick and one registry value. "Check for updates" asks GitHub in the background and offers the download page. "Mark up" opens the file in Paint and the card follows the save. And WebP, HEIC and AVIF now load through Windows Imaging Component, so pictures that GDI+ never knew about stop failing silently.

## 0.2.8 — 2026-11-04

空绳子不再贴顶出现。基于 0.2.7。

### 改动

- **绳子上没有图时，指针贴顶不再放绳。** 0.2.5 让空绳也下来，是为了解决「贴顶什么都不出现，像应用没在跑」；用下来代价更大：去点 Wi-Fi、电池、时钟时空绳总要滑下来挡一下，而上面本来也没有东西可拿。
  - 现在空绳只在你主动叫的时候出现：快捷键（默认 `⌃⌥T`）、菜单栏「显示晾衣绳」、「挂到 Picline」或截图挂图之后，它自然就有图了。
  - 判断依据是「有没有挂着的图」，不是「有没有挂过图」：刚拍下、还在飞入途中的也算，所以新图挂上来的那一刻，绳子照旧会下来给你看一眼。
  - 有图时手感一点没变：指针碰到菜单栏仍是 0.06 秒缓冲、0.26 秒落定。
  - 菜单栏图标仍常驻，空绳时变淡，鼠标停上去写着「晾衣绳上是空的」—— 空着的时候靠它确认应用还在。
  - 触发规则从 60Hz 循环里抽成 `RevealPolicy`（开关 / 修饰键 / 菜单栏点击抑制 / 全屏 / 张数），加了 6 项测试钉住，其中一项专门守着「空绳不出现」。
- **Windows 端同步。** 空绳同样不再贴顶出现；托盘和 `Ctrl + Alt + T` 仍然能把它叫出来。
- **Windows 端补上了应用图标。** 之前 exe 里根本没有图标资源，托盘、标题栏、资源管理器里显示的是 Windows 那个通用程序图标。现在把图标编进 exe：16 / 20 / 24 / 32 / 40 / 48 / 64 / 128 / 256 九种尺寸，托盘、标题栏、资源管理器都用它。
  - 16 / 20 / 24 这三个尺寸是照着主图重画的：主图细节多，直接缩到 16 像素会糊成一团；重画版保留「米白圆角 + 麻绳 + 夹子 + 两张照片」这几个特征，缩到 16 还认得出。
  - 32 以上直接用主图缩放。代价是 exe 大了 130 KB 左右，换来的是一个看着像自己的程序。
  - 托盘上用的不是这张彩色图，而是同一套图案的**单色线条版**：任务栏深色就画白线，浅色就画黑线。判断依据是注册表 `SystemUsesLightTheme`，在「设置 → 个性化 → 颜色」里切换深浅色时，`WM_SETTINGCHANGE` 会带着 `ImmersiveColorSet` 过来，托盘图标当场换掉，不用重启。

### English

An empty line no longer drops when the pointer reaches the top of the screen. 0.2.5 added that so the app could not look dead; in use the cost was higher than the benefit — every trip to the Wi-Fi menu pulled a bare rope over the screen, and there was nothing on it to take. The shortcut, the menu bar item and the Finder entry still open it, and a new screenshot brings it down exactly as before. Windows behaves the same way.

## 0.2.7 — 2026-11-02

贴顶唤出可以要求按住一个键了。基于 0.2.6。

### 新增

- **「指针停在菜单栏时」可以再加一道条件：按住某个键。** 菜单栏 → 放下晾衣绳 →「需要按住按键」，可选不需要、`⌘ Command`、`⌥ Option`、`⌃ Control`、`⇧ Shift` 五档，默认仍然是「不需要」。
  - 选一个键之后，只有那个键按住时把指针推到屏幕顶才会放绳；不按就什么都不发生。适合「一天要摸几十次菜单栏、又不想每次都被绳子挡一下」的用法。
  - 修饰键是每帧直接读键盘状态（1/60 秒），按下即刻生效，感觉不到延迟；已经放下的绳子不会因为松手而收回，收回仍然只看指针离得远不远。
  - 这是叠加在「指针停在菜单栏时」上的条件：把那个开关关掉，这一项会变灰，因为指针本来就进不来。
  - 快捷键（默认 `Control + Option + T`）不受影响，仍然随时可以叫出绳子；它也能在「快捷键 → 更改快捷键…」里改。
- **Windows 端同步了同一条设置。** 托盘右键 →「贴顶唤出」→ 不需要按键 / 按住 `Ctrl` / 按住 `Alt` / 按住 `Shift`，选择记在 `%LOCALAPPDATA%\Picline\settings.txt`，重启后保留。
- **Windows 端的快捷键也能改了（0.1.9）。** 之前 `Ctrl + Alt + T` 是写死的。现在托盘右键 →「快捷键：Ctrl + Alt + T…」，在弹出的窗口里直接按下新的组合即可；`Esc` 取消，`Delete` 取消这条快捷键；组合被别的程序占用时会弹窗提示并保留原来那个。`Ctrl + Alt + Shift + Q` 仍然固定不可改 —— 留着当出问题时的退路。

### 修复

- 卡片右键菜单的标题改成先本地化再拼张数，否则翻译检查会把「复制 / 打开 / 存储到桌面」这几条当成没人使用的字符串。行为不变。

### English

Bringing the line down can now require a key to be held. Under the menu bar icon: Bring the line down → Only with a key held, choose none, ⌘, ⌥, ⌃ or ⇧. With a key chosen, the pointer alone no longer brings the line down — useful if you reach for the menu bar all day and do not want the rope in the way. The modifier is read from the keyboard every frame, so it takes effect immediately; letting go of the key does not retract a line that is already down. Windows has the same setting in its tray menu (Ctrl, Alt or Shift), remembered across restarts.

# 更新记录

## 0.2.6 — 2026-11-02

贴顶几乎即时，可以一次选几张一起用。基于 0.2.5。

### 新增

- **Shift 连选。** 先单击一张，再按住 `Shift` 单击另一张，两张之间的全部选上；反着点也一样。`Command` 单击是加选或取消单张。
  - 选中的卡片外面套一圈蓝色描边，图片本身不被遮住。
  - 选好之后按住其中任意一张拖：拖进微信、QQ 这类聊天窗口就是一起发出去，拖进文件夹或桌面就是一起拷进去，拖到别的 app 也是一起送过去。拖的时候它们像一叠纸片一样错开一点。
  - 选好之后普通点一下其中一张，松手时才收敛成那一张（和访达一致），所以「选一组 → 按住其中一张拖走」不会先把选择打散。
  - 绳子收起来时自动清空选择，不留上一次的暗选中。
- **右键菜单对整组生效。** 选中三张，在其中任意一张上右键，「存储到桌面」就是三张一起存到桌面，「隔空投送」就是三张一起投送；复制、打开、在访达中显示、取下、移到废纸篓同理。菜单项标题会带上张数，例如「存储到桌面 · 3 张」。只单击了一张、没有连选时，仍然只对那一张生效。
  - 「存储到桌面」对截图文件夹里的图是移动，对别处来的图是复制 —— 后者不把你原来的文件从原文件夹里搬走。
  - 选了一组时「取下左侧全部 / 右侧全部」置灰：一组里挑不出一张当基准，这两个问题不成立。
  - 左上角叉号仍然只取下它自己那一张，不会因为选了一组就连带清掉。
- **卡片右键菜单里加了「全部取下」。** 在这之前只能「取下单个」或「取下左侧全部 / 右侧全部」，想把绳子清空得一张张来；菜单栏图标里虽然有「全部取下」，但手正在绳子上时够不着。现在右键任意一张图，最底下就是它，一次把整条绳子收干净。
  - 走的是和卡片左上角叉号同一条路：存在 Picline 自己文件夹里的截图移进废纸篓，桌面上等别处的图只是离开绳子，文件不动。
  - 前几张依次落下，只有第一张有声音。

### 改进

- **指针碰到菜单栏，绳子就下来了。** 之前要在菜单栏停 0.25 秒，手感上像「等一下才出来」。现在只剩 0.06 秒的极小缓冲 —— 指针一落到菜单栏上，眼前就是绳子往下滑，随后 0.26 秒落定。
  - 这 0.06 秒不为「等一下」，只为挡掉「只是从顶部穿过去」的指针：从屏幕顶端划到另一块屏幕、或者顺手划过菜单栏，不会把绳子带走。
  - 轮询间隔从 1/30 秒加密到 1/60 秒，否则 0.06 秒的缓冲会被轮询本身的粗糙度放大成 0.1 秒。
  - 下滑动画同时收紧：从 0.42 秒的弹性改为 0.26 秒、几乎不回弹，落下来是「已经在那儿」的感觉，不是「弹出来」。
  - 去点菜单栏里的菜单时，绳子仍可能闪一下；点完那一下立刻收回，并且只要指针还在菜单栏里就不会再冒出来。

### 改动

- **单击不再复制。** 之前单击卡片会把图写进剪贴板，现在单击只是选中；复制挪到右键菜单（本来就有）。少了一个「手一抖就把剪贴板换掉」的坑。

### Windows 版

同一个仓库的 `windows/` 现在是 Windows 端源码，版本 0.1.7，交互与这一版一致：单击选中、`Shift` 连选、`Ctrl` 加选、整组拖拽、右键菜单对整组生效、选了一组时左右两侧置灰。唯一的差别是「复制图片」仍只复制右键的那一张 —— 剪贴板一次只放得下一张位图。

Windows 的 exe 单独出包，不附在这个 Release 里。

## 0.2.5 — 2026-11-02
空绳子也能唤出。基于 0.2.4。

### 修复

- **绳子上没有图时，指针停在菜单栏也会把绳子放下来。** 之前空绳子会一直藏着 —— 只有快捷键和菜单能把它叫出来，鼠标推到屏幕顶部什么都不会发生，看上去像应用没在跑。现在空绳子和挂着图时一样，指针在菜单栏停 0.25 秒就滑下来，绳子中间显示一句「截图后，图片会挂到这里」。
  - 窗口改为常驻待命：不再在「绳子上没图」时把面板撤掉，而是保留在上面看不见的位置，随时能滑下来；收起来时仍然不留窗口，不会挡住任何东西。
  - 挂满之后又被取空的绳子会自己收回去，但下一次指针回到菜单栏还能再放下来。
  - 全屏应用下仍然不打扰（除非你用快捷键或菜单主动打开）。

## 0.2.4 — 2026-11-02

访达入口改成「打开方式」。基于 0.2.3。

### 改动

- **从访达挂图的主入口改为：右键 → 打开方式 → Picline。** 声明 `CFBundleDocumentTypes`（`public.image`，角色 Viewer，`LSHandlerRank = Alternate`），并实现 `application(_:openFiles:)`；选中的图会被复制一份进应用并挂到绳子上，原文件之后随意改动都不影响卡片。
  - 这条走 LaunchServices 的文件类型声明，装完即生效，不依赖系统「服务」菜单的刷新。
  - QSpace 等第三方文件管理器的「打开方式」走同一套机制，同样可用；也可以把图直接拖到应用图标上。
- **「服务 → 挂到 Picline」保留但不再是主推。** `NSServices` 声明仍在，同时按对照实验去掉了多余的 `NSSendTypes`（只保留 `NSSendFileTypes`）——同时声明两者会让系统把它当成粘贴板数据服务，选中文件时反而匹配不上。即便如此，adhoc 签名下这条菜单在 macOS 15 上仍时有时无（实测：同一台机器，重装一次就消失），所以文档改为以「打开方式」为准。

## 0.2.3 — 2026-11-02

访达服务。基于 0.2.2。

### 新增

- **访达右键 → 服务 → 挂到 Picline。** 选中任意图片（一张或多张），复制一份进应用并挂到绳子上，不用先复制到剪贴板。
  - 走系统 `NSServices`（`Info.plist` 里声明，`NSApp.servicesProvider` 应答），因此只要 app 显示「服务」子菜单就能用，包括 QSpace 这类第三方文件管理器；找不到时可在「系统设置 → 键盘 → 键盘快捷键 → 服务 → 文件与文件夹」里勾选，还可以就地分配快捷键。
  - 挂上去的是**副本**：原文件之后被移动、改名或删除，绳子上的卡片不受影响。
  - 应用没在运行时，系统会先把它唤起来，再挂图。
  - 除了文件形式的图片，也接住只带位图数据（TIFF / PNG）的选中内容。
  - 没做 Finder 扩展（`.appex`）：那需要 Apple 开发者签名与沙盒才能被系统加载，adhoc 签名装不上。

### 改动

- 修正「接收剪贴板图片」的说明：图片文件来自任何文件夹都可以挂，不再写成「需位于已添加的截图文件夹中」。
- README 补全操作表：把绳子放下来、单张图的每个手势、右键菜单每一项的出现条件、访达服务的开启方法。

## 0.2.2 — 2026-11-01

发版流程版。**应用功能与 0.2.1 完全一致**，没有任何代码改动，这一版存在的意义是验证「推 tag 即出包」。

### 新增

- **GitHub Actions 自动发版**（`.github/workflows/release.yml`）：推一个 `v*` 的 tag，云端 `macos-14` 机器自动编译通用二进制（arm64 + x86_64）、验签、打 dmg、挂载自检、上传产物，再从本文件抽出对应版本的说明，用 `gh release create` 发布 Release。不再需要本地跑脚本、手动传附件。
- 也支持在 Actions 页面点「Run workflow」手动触发：不带 tag，只编译并留下产物（14 天），不发布 Release。

### 改动

- 版本号由 tag 决定，内部号用 Actions 的 run number；本地直接跑脚本时退回默认值 `0.2.2 (13)`。
- 合并了几处只影响 CI 的小改动（回调与菜单项补 `@MainActor`，云端 Swift 版本较新、actor 隔离检查更严）。本地编译行为不变。

### 升级建议

装 0.2.1 的可以不动。除非你想确认自动构建出来的包和手工包一致，那可以下这个覆盖安装——安装后「关于」里显示的版本应是 `0.2.2`，括号里的内部号由流水线编号决定（云端构建是 3，本地脚本默认 13）。

## 0.2.1 — 2026-11-01

隔空投送 + 长按预览。基于 0.2.0。

### 新增

- **右键菜单「隔空投送」。** `Line.swift` 新增 `airdrop(_:)`，走系统 `NSSharingService(.sendViaAirDrop)`：弹出 AirDrop 窗口列出附近设备，选中即发送，绳子上的图不消失。文件已不存在时该项置灰，不弹窗。
  - 发送在菜单关闭之后执行（`DispatchQueue.main.async`），避免菜单的事件循环里再开窗口。
  - 发送前 `NSApp.activate`，因为绳子本身是不抢焦点的悬浮条，AirDrop 窗口需要应用在前台才看得见。
- **长按图片 = 快速查看。** 按住 0.45 秒直接进系统预览，之后左右方向键翻整条绳子，空格或 Esc 关闭。三种输入设备（内建触控板、妙控鼠标、普通鼠标）行为一致。

### 改动

- **「标记」的手势位置变了。** 长按原先给标记，现在给预览。标记改为：力触控（触控板）+ 中键（带滚轮的鼠标）+ 右键菜单，三个入口都没有丢。
- 版本号 `0.2.0 (11)` → `0.2.1 (12)`。

### 未改动

- 单击仍是复制，双击仍是打开，右键菜单原有项全部保留（含「快速查看」）。
- 老张的收图与第三方剪贴板逻辑不动。

### 说明

- 「左键选中 + 空格预览」这条没有做。`LinePanel.canBecomeKey` 恒为 `false`，是上游刻意的设计：绳子永远不抢你正在用的 App 的键盘焦点。要支持空格只能改成抢焦点，或挂需要「辅助功能」权限的全局事件拦截，两者代价都大于收益。

## 0.2.0 — 2026-10-31

多桌面（Spaces）修复版。基于 Picline 0.1.9 源码。

### 修复

- **晾衣绳在多桌面下无法显示。** macOS 会把带 `canJoinAllSpaces` 的窗口在 `orderOut` / `orderFront` 之后永久绑定到某一个 Space，换桌面后再拉绳子什么都出不来（上游 [issue #80](https://github.com/alejandrobujan/tendedero/issues/80)）。
  - `AppDelegate.swift`：切换桌面通知回调中，0.8 秒动画结束后复检一次窗口所在 Space。
  - `AppDelegate.swift`：新增 `keepOnActiveSpace()`，`panel.isOnActiveSpace == false` 时重建窗口，`contentView` 与全部状态原样迁移。
  - `AppDelegate.swift`：把绳子拉下来的瞬间（`setRevealed(true)`）也补检一次。

### 改动

- 版本号 `0.1.9 (10)` → `0.2.0 (11)`。
- `scripts/build-picline.sh`：release 默认构建通用二进制（arm64 + x86_64）；构建前清空旧 bundle，避免残留旧的本地化与图标。
- 新增 `scripts/package-dmg.sh`：一条命令产出可分发的 dmg（含 `Applications` 快捷方式与安装说明）。

### 未改动

- `ClipboardWatcher.swift`、`CaptureReceiver.swift` 等老张的收图与第三方剪贴板逻辑，完全保持原样。

### 已知限制

- adhoc 签名，未做 Apple 公证。他人下载后首次打开需在「系统设置 → 隐私与安全性」点「仍然打开」，或执行 `xattr -dr com.apple.quarantine /Applications/Picline.app`。
- bundle id 沿用 `local.captureline.preview`，安装后会覆盖旧版 Picline，偏好设置保留。

## 0.1.9 — 上游基线

见 Picline 0.1.9 源码包（`base_revision` 2c3ffd95）。
