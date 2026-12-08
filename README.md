# 声光采样台的时间基准接续与事件拼片

两路本地计数和样本按实际台架事件时刻写入同一份原始记录，供独立核对相位关系。 采集记录为本地合成数据。回放时钟周期为 `core_clk` 10 ns、`gate_clk` 25 ns、`audio_clk` 40 ns。

`ref_gate` 和 `ref_audio` 分别标记采到公共参考，身份在各自 `*_ref_id`，本地位置在 `*_count`。`gate_event` 选通时，`gate_edge=0` 为开始，1 为结束。`sample_valid` 选通 14 位双补码 PCM 字。

## 记录格式

- `ref-over-wrap`。事件位于两侧计数回卷前后，两个参考身份的到达次序与光门沿不同。
- `audio-epoch-break`。光门开始后声轨域复位，旧标记迟到时新参考身份也在形成。

`captures/` 中每行是所有信号在一次输入变化时的快照。第一列为相对起点的十进制 ns 数，其他各列按下表顺序用十六进制表示。未列出的时刻保持上一组值。时钟由波形台架自己产生。

| 信号 | 位宽 |
| --- | ---: |
| `reset_core` | 1 |
| `reset_gate` | 1 |
| `reset_audio` | 1 |
| `ref_gate` | 1 |
| `ref_audio` | 1 |
| `gate_ref_id` | 8 |
| `audio_ref_id` | 8 |
| `gate_count` | 16 |
| `audio_count` | 16 |
| `gate_event` | 1 |
| `gate_edge` | 1 |
| `event_id` | 8 |
| `sample_valid` | 1 |
| `pcm` | 14 |
| `take` | 1 |

## 离线运行

工具版本为 Icarus Verilog 11.0、Yosys 0.23，使用 GNU Make。输入记录的 VCD 和探针的综合网表默认写入 `out/`。

```sh
make trace CASE=ref-over-wrap
make synth
```

将 `CASE` 切换到另外一份采集记录即可独立回放。`trace` 显示原始线序和信号变化。`synth` 默认使用 `rtl/capture_tap.v` 的单拍输入探针。可指定 `TOP`、`RTL` 和 `OUT`，分别设置 Verilog 顶层、源码列表和输出目录。
