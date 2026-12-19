# H3C Magic NX30 Pro NMBM 构建

在 GitHub **Actions → Build NX30 Pro NMBM → Run workflow** 选择 `layout`：

| 选项 | UBI 偏移 / 大小 | 产物名称中的机型标识 |
| --- | --- | --- |
| `64m`（默认，原目标） | `0x580000` / `0x4000000` | `h3c_magic-nx30-pro-nmbm` |
| `112m` | `0x580000` / `0x7000000` | `h3c_magic-nx30-pro-nmbm-112m` |

两种布局共用 `nx30pro-nmbm.config` 的软件包配置。CI 必须同时找到所选布局的 `factory.bin` 和 `sysupgrade.bin` 才会上传固件制品。`112m` 沿用[历史 112 MiB 布局](https://github.com/jerryhan77/immortalwrt-mt798x/tree/78cf22edddf07443d8f0506c9f361d3498475189)的 108 MiB `factory.bin` 大小限制，实际可用存储还要扣除 UBI 和固件本身的占用。

`112m` 只用于 **已安装兼容的 NMBM U-Boot、并且已选中匹配的 112 MiB 布局**的设备。这个目标不会生成或更改 U-Boot/BL2。不要跨布局强制 `sysupgrade`；第一次迁移或从使用其他设备标识的旧固件切换时，先核对 U-Boot 的分区表和恢复方式。启动后可用 `cat /proc/mtd` 核实 `ubi` 大小为 `07000000`。

大分区覆盖原来的 `pdt_data` / `pdt_data_1` / `exp` / `plugin` 区域，但保留 `Factory` 分区及无线校准数据。迁移前另存整片闪存备份及原有接口 MAC。大分区版不从已被覆盖的 `pdt_data_1` 读取 MAC，不保证自动沿用原 MAC，尤其是 PPPoE 或上游绑定 MAC 时请先记录。参考 [NMBM / 原厂 YAFFS 的风险说明](https://github.com/hanwckf/immortalwrt-mt798x/issues/112#issuecomment-1711850559)。