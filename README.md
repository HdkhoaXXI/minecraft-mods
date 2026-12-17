<p align="center"><b><a href="#english">English</a> · <a href="#tieng-viet">Tiếng Việt</a></b></p>

<a id="english"></a>

# Fox AI – Fabric mod for Minecraft 26.3

A work-in-progress Fabric mod that aims to give Minecraft foxes smarter behavior.
Before changing the AI, I mapped how the vanilla fox actually works by reading the game's decompiled source code, and built tooling to keep that research tied to the code.

<!-- Thêm ảnh/GIF trong game khi có:
<p align="center"><img src="LINK_ANH" width="600" alt="Fox AI in game"></p>
-->

## Status

| Part | State |
|---|---|
| Fox mechanics research (`FOX_WIKI.html`) | ✅ 20 sections from `Fox.java` (1,522 lines): attributes, state flags, NBT, AI goals, trust, hunting sequence, interception points, interactive 3D logic map |
| Data change | ✅ Foxes also accept **cod** and **salmon** as food (`fox_food` item tag) |
| Dev tooling (`tools/`) | ✅ PowerShell toolkit: build/run shortcuts, wiki server, weights computed from MC source for the 3D map |
| CI | ✅ GitHub Actions builds the mod on every push |
| New AI behaviors (Mixins) | 🚧 Planned |

## Requirements

| | Version |
|---|---|
| Minecraft | 26.3 |
| Fabric Loader | ≥ 0.20.1 |
| Fabric API | 0.169.0+26.3 |
| Java | 25 |

## Build and install

```bash
./gradlew build            # Windows: .\gradlew.bat build
```

Copy the `.jar` from `build/libs/` into your `.minecraft/mods/` folder (Fabric Loader and Fabric API must be installed).
To test in a dev client: `./gradlew runClient`.

## Fox Wiki

Open `FOX_WIKI.html` in a browser (Vietnamese). It documents the vanilla fox from source code only, with a searchable index and a 3D map of how goals and rules depend on each other.

---

<a id="tieng-viet"></a>

# Fox AI – mod Fabric cho Minecraft 26.3

Mod Fabric đang phát triển, mục tiêu là làm cho cáo trong Minecraft thông minh hơn.
Trước khi sửa AI, mình đọc mã nguồn đã dịch ngược của game để nắm chính xác cáo gốc hoạt động thế nào, và viết công cụ để phần nghiên cứu luôn bám theo code.

## Trạng thái

| Phần | Tình trạng |
|---|---|
| Nghiên cứu cơ chế cáo (`FOX_WIKI.html`) | ✅ 20 mục từ `Fox.java` (1.522 dòng): thuộc tính, cờ trạng thái, NBT, danh sách Goal, cơ chế tin tưởng, chuỗi vồ mồi, điểm can thiệp, bản đồ logic 3D tương tác |
| Thay đổi dữ liệu | ✅ Cáo ăn được thêm **cá tuyết** và **cá hồi** (tag vật phẩm `fox_food`) |
| Công cụ (`tools/`) | ✅ Bộ lệnh PowerShell: build/chạy nhanh, máy chủ wiki, tính trọng số bản đồ 3D từ mã nguồn MC |
| CI | ✅ GitHub Actions tự build mod mỗi lần push |
| Hành vi AI mới (Mixin) | 🚧 Đang lên kế hoạch |

## Build và cài đặt

```bash
./gradlew build            # Windows: .\gradlew.bat build
```

Chép file `.jar` trong `build/libs/` vào thư mục `.minecraft/mods/` (cần cài sẵn Fabric Loader và Fabric API).
Chạy thử bản dev: `./gradlew runClient`.

## Fox Wiki

Mở `FOX_WIKI.html` bằng trình duyệt. Wiki mô tả cáo gốc chỉ dựa trên mã nguồn, có ô tìm kiếm và bản đồ 3D thể hiện quan hệ giữa các Goal và luật.

---

License: [CC0-1.0](LICENSE)
