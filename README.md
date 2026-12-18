# Thẩm định dự án đầu tư CapEx bằng NPV, IRR và thời gian hoàn vốn

> **Nhóm chuyên môn:** Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn | **Kho độc lập:** `vbc-official/fin-capex-npv-irr-appraisal` | **Giấy phép:** MIT

Đánh giá tính khả thi tài chính của các dự án đầu tư tài sản cố định (CapEx) như mở nhà máy, mua dây chuyền máy móc, mở rộng chi nhánh mới thông qua các chỉ tiêu NPV, IRR, MIRR, Thời gian hoàn vốn có chiết khấu và phân tích rủi ro.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Thẩm định dự án đầu tư CapEx bằng NPV, IRR và thời gian hoàn vốn** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 5 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Doanh nghiệp đứng trước quyết định đầu tư CapEx lớn (xây xưởng, mua thiết bị, triển khai hệ thống ERP, mở chuỗi cửa hàng).
- Cần so sánh và lựa chọn giữa nhiều phương án đầu tư khác nhau (ví dụ: mua máy mới vs thuê ngoài, mở 1 xưởng lớn vs 2 xưởng nhỏ).
- Hội đồng quản trị yêu cầu báo cáo thẩm định tài chính khách quan trước khi phê duyệt giải ngân vốn đầu tư.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `fin-capex-npv-irr-appraisal` để thực hiện: Thẩm định dự án đầu tư CapEx bằng NPV, IRR và thời gian hoàn vốn."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Thẩm định dự án đầu tư CapEx bằng NPV, IRR và thời gian hoàn vốn."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Thẩm định dự án đầu tư CapEx bằng NPV, IRR và thời gian hoàn vốn."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Chuẩn mực tài chính doanh nghiệp (Corporate Finance) về định giá dòng tiền chiết khấu (DCF) và ngân sách vốn (Capital Budgeting).
- Thông tư 45/2013/TT-BTC và các thông tư sửa đổi về khung thời gian trích khấu hao tài sản cố định.
- Luật Thuế TNDN về lá chắn thuế từ khấu hao (Depreciation Tax Shield) và ưu đãi thuế đầu tư (nếu thuộc địa bàn/ngành nghề ưu đãi).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Tổng mức đầu tư ban đầu (CapEx)** | Chi phí mua sắm thiết bị, xây lắp, lắp đặt, cấp phép, chi phí vốn lưu động ban đầu (Initial Working Capital). |
| **Vòng đời dự án & Khấu hao** | Số năm khai thác kinh tế của dự án và thời gian khấu hao tài sản theo quy định. |
| **Dự báo dòng tiền hoạt động** | Doanh thu tăng thêm (hoặc chi phí tiết kiệm được), chi phí vận hành hằng năm và nhu cầu vốn lưu động tăng thêm. |
| **Chi phí sử dụng vốn (WACC / Hurdle Rate)** | Tỷ suất sinh lời tối thiểu kỳ vọng của dự án dựa trên cấu trúc vốn vay và vốn chủ sở hữu. |
| **Giá trị thanh lý cuối kỳ** | Giá trị thu hồi dự kiến của tài sản và vốn lưu động khi kết thúc vòng đời dự án. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Tổng mức đầu tư ban đầu (CapEx)": "<Chi phí mua sắm thiết bị, xây lắp, lắp đặt, cấp >",
  "Vòng đời dự án & Khấu hao": "<Số năm khai thác kinh tế của dự án và thời gian >",
  "Dự báo dòng tiền hoạt động": "<Doanh thu tăng thêm (hoặc chi phí tiết kiệm được>",
  "Chi phí sử dụng vốn (WACC / Hurdle Rate)": "<Tỷ suất sinh lời tối thiểu kỳ vọng của dự án dựa>",
  "Giá trị thanh lý cuối kỳ": "<Giá trị thu hồi dự kiến của tài sản và vốn lưu đ>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Xác định dòng tiền tăng thêm (Incremental Cash Flows) của dự án
  - Chỉ tính các dòng tiền phát sinh thêm do dự án mang lại (bỏ qua chi phí chìm - Sunk Costs, nhưng tính chi phí cơ hội của tài sản đang có).
  - Tách riêng năm 0 (Chi đầu tư CapEx + Vốn lưu động ban đầu) và các năm vận hành (từ năm 1 đến năm N).

### Bước 2: Tính Dòng tiền tự do của dự án (Project Free Cash Flow)
  - Tính Lợi nhuận hoạt động sau thuế (NOPAT = EBIT x (1 - Thuế suất TNDN)), cộng lại Khấu hao (vì là chi phí không bằng tiền).
  - Trừ đi CapEx bổ sung trong kỳ và Mức tăng vốn lưu động ròng (Delta NWC); cộng lại giá trị thanh lý và thu hồi NWC ở năm cuối.

### Bước 3: Xác định Tỷ suất chiết khấu (WACC / Hurdle Rate)
  - Tính WACC dựa trên tỷ trọng Nợ vay (sau lá chắn thuế) và Vốn chủ sở hữu, có cộng thêm phần bù rủi ro dự án mới nếu cần.
  - Thiết lập ngưỡng Hurdle Rate tối thiểu của doanh nghiệp để làm chuẩn so sánh.

### Bước 4: Tính các chỉ tiêu thẩm định NPV, IRR, MIRR, PI và Payback
  - Tính Giá trị hiện tại ròng (NPV), Tỷ suất hoàn vốn nội bộ (IRR), MIRR (khắc phục nhược điểm tái đầu tư của IRR) và Chỉ số sinh lời (PI).
  - Tính Thời gian hoàn vốn thông thường (Payback) và Thời gian hoàn vốn có chiết khấu (Discounted Payback).

### Bước 5: Phân tích kịch bản, độ nhạy và ra khuyến nghị đầu tư
  - Chạy 3 kịch bản (Tốt - Cơ sở - Xấu) và tìm điểm hòa vốn tài chính (NPV = 0) đối với doanh thu hoặc chi phí đầu tư.
  - Đưa ra kết luận rõ ràng: Chấp nhận, Từ chối hoặc Điều chỉnh quy mô/giai đoạn đầu tư (Phased CapEx).

## 6. Công thức, Định mức & Quy tắc kiểm soát

- NPV = Tổng [FCFF(t) / (1 + WACC)^t] (t từ 0 đến N). Dự án khả thi khi NPV > 0.
- IRR là nghiệm tỷ suất chiết khấu làm cho NPV = 0. Dự án khả thi khi IRR > WACC (Hurdle Rate).
- PI (Profitability Index) = Giá trị hiện tại dòng tiền tương lai / Vốn đầu tư ban đầu. Khả thi khi PI > 1.0.
- FCFF(t) = EBIT(t) x (1 - Tax Rate) + Khấu hao(t) - CapEx(t) - Delta NWC(t).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Dùng Lợi nhuận kế toán (Net Income) thay vì Dòng tiền tự do (Free Cash Flow) để tính NPV/IRR, bỏ quên vốn lưu động bị chôn thêm.
- [!] Tính trùng chi phí lãi vay vào cả dòng tiền dự án (trừ lãi vay) lẫn tỷ suất chiết khấu WACC.
- [!] Quên tính chi phí cơ hội (ví dụ: dùng mặt bằng nhà xưởng đang có nhưng đáng lẽ cho thuê được tiền) hoặc tính nhầm chi phí chìm đã chi trước đó.

### Checklist đầu ra bắt buộc
- [ ] Mô hình thẩm định tài chính dự án CapEx (CapEx Appraisal Model) theo năm.
- [ ] Bảng tổng hợp các chỉ tiêu: NPV, IRR, MIRR, PI, Thời gian hoàn vốn giản đơn & chiết khấu.
- [ ] Bảng phân tích độ nhạy và 3 kịch bản (Base / Upside / Downside).
- [ ] Báo cáo tóm tắt khuyến nghị đầu tư trình Hội đồng quản trị (Investment Memo).

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/fin-capex-npv-irr-appraisal.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\fin-capex-npv-irr-appraisal` (Windows) hoặc `~/.gemini/config/plugins/fin-capex-npv-irr-appraisal` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/fin-capex-npv-irr-appraisal/` vào `.agents/skills/fin-capex-npv-irr-appraisal` hoặc `.claude/skills/fin-capex-npv-irr-appraisal`.

### Cấu trúc tệp trong Repository
```text
fin-capex-npv-irr-appraisal/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/fin-capex-npv-irr-appraisal/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
