# 边缘板的普通水位、人工来件和就绪

接线和公开字段见 [板卡接口](板卡接口.md)。在安装 Icarus Verilog 11.0 的环境中运行 `sh bench/run.sh 1`、`sh bench/run.sh 2`、`sh bench/run.sh 3`。脚本将外设来件和握手波形写入 `build/source.vcd`。

`sh bench/run-handoff.sh 1` 和 `sh bench/run-handoff.sh 2` 分别驱动普通读口停顿和同一时基上有两路水位、接手申请、人工补充及管理口停顿的来件。保持的读回信号为夹具给出的接线时序。
