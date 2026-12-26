# traffic_ip - Dieu khien den giao thong nga tu (FSM)
Ho ten: [Ngo Thi Kim Phuong] | MSSV: [DT070236]
IP dieu khien den giao thong 2 huong (NS, EW) bang FSM, thoi gian cac pha cau hinh duoc, co che do dem.
Chay tren Arty A7-35 (xc7a35ticsg324-1L), Vivado 2022.
## Cau truc
- rtl/: traffic_ip.v (IP loi), traffic_top.v (wrapper cho Arty)
- tb/: tb_traffic_ip.v
- constraints/: arty.xdc
- ip_repo/: IP da dong goi
- bitstream/: traffic_top.bit
- docs/: bao cao va hinh anh

## Mo phong
Them rtl/traffic_ip.v va tb/tb_traffic_ip.v vao Vivado, Run Behavioral Simulation, go `run 130 us`.

## Chay tren board
Set traffic_top la top, Generate Bitstream, Program Device. SW0 = che do dem, BTN0 = reset.
## Ket qua mo phong
<img width="1920" height="2560" alt="tat" src="https://github.com/user-attachments/assets/cc06735d-ea1d-4153-b5bb-cf1c02ba647d" />
https://github.com/user-attachments/assets/06234b65-75dc-467a-91d0-ab0ad1ca500f

