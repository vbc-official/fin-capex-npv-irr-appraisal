#!/usr/bin/env python3
"""Python runner and input validator for fin-capex-npv-irr-appraisal."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "235",
  "slug": "fin-capex-npv-irr-appraisal",
  "title": "Thẩm định dự án đầu tư CapEx bằng NPV, IRR và thời gian hoàn vốn",
  "description": "Đánh giá tính khả thi tài chính của các dự án đầu tư tài sản cố định (CapEx) như mở nhà máy, mua dây chuyền máy móc, mở rộng chi nhánh mới thông qua các chỉ tiêu NPV, IRR, MIRR, Thời gian hoàn vốn có chiết khấu và phân tích rủi ro.",
  "category": "Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Tổng mức đầu tư ban đầu (CapEx)",
      "detail": "Chi phí mua sắm thiết bị, xây lắp, lắp đặt, cấp phép, chi phí vốn lưu động ban đầu (Initial Working Capital)."
    },
    {
      "field": "Vòng đời dự án & Khấu hao",
      "detail": "Số năm khai thác kinh tế của dự án và thời gian khấu hao tài sản theo quy định."
    },
    {
      "field": "Dự báo dòng tiền hoạt động",
      "detail": "Doanh thu tăng thêm (hoặc chi phí tiết kiệm được), chi phí vận hành hằng năm và nhu cầu vốn lưu động tăng thêm."
    },
    {
      "field": "Chi phí sử dụng vốn (WACC / Hurdle Rate)",
      "detail": "Tỷ suất sinh lời tối thiểu kỳ vọng của dự án dựa trên cấu trúc vốn vay và vốn chủ sở hữu."
    },
    {
      "field": "Giá trị thanh lý cuối kỳ",
      "detail": "Giá trị thu hồi dự kiến của tài sản và vốn lưu động khi kết thúc vòng đời dự án."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Xác định dòng tiền tăng thêm (Incremental Cash Flows) của dự án",
      "actions": [
        "Chỉ tính các dòng tiền phát sinh thêm do dự án mang lại (bỏ qua chi phí chìm - Sunk Costs, nhưng tính chi phí cơ hội của tài sản đang có).",
        "Tách riêng năm 0 (Chi đầu tư CapEx + Vốn lưu động ban đầu) và các năm vận hành (từ năm 1 đến năm N)."
      ]
    },
    {
      "stepTitle": "Tính Dòng tiền tự do của dự án (Project Free Cash Flow)",
      "actions": [
        "Tính Lợi nhuận hoạt động sau thuế (NOPAT = EBIT x (1 - Thuế suất TNDN)), cộng lại Khấu hao (vì là chi phí không bằng tiền).",
        "Trừ đi CapEx bổ sung trong kỳ và Mức tăng vốn lưu động ròng (Delta NWC); cộng lại giá trị thanh lý và thu hồi NWC ở năm cuối."
      ]
    },
    {
      "stepTitle": "Xác định Tỷ suất chiết khấu (WACC / Hurdle Rate)",
      "actions": [
        "Tính WACC dựa trên tỷ trọng Nợ vay (sau lá chắn thuế) và Vốn chủ sở hữu, có cộng thêm phần bù rủi ro dự án mới nếu cần.",
        "Thiết lập ngưỡng Hurdle Rate tối thiểu của doanh nghiệp để làm chuẩn so sánh."
      ]
    },
    {
      "stepTitle": "Tính các chỉ tiêu thẩm định NPV, IRR, MIRR, PI và Payback",
      "actions": [
        "Tính Giá trị hiện tại ròng (NPV), Tỷ suất hoàn vốn nội bộ (IRR), MIRR (khắc phục nhược điểm tái đầu tư của IRR) và Chỉ số sinh lời (PI).",
        "Tính Thời gian hoàn vốn thông thường (Payback) và Thời gian hoàn vốn có chiết khấu (Discounted Payback)."
      ]
    },
    {
      "stepTitle": "Phân tích kịch bản, độ nhạy và ra khuyến nghị đầu tư",
      "actions": [
        "Chạy 3 kịch bản (Tốt - Cơ sở - Xấu) và tìm điểm hòa vốn tài chính (NPV = 0) đối với doanh thu hoặc chi phí đầu tư.",
        "Đưa ra kết luận rõ ràng: Chấp nhận, Từ chối hoặc Điều chỉnh quy mô/giai đoạn đầu tư (Phased CapEx)."
      ]
    }
  ],
  "rules": [
    "NPV = Tổng [FCFF(t) / (1 + WACC)^t] (t từ 0 đến N). Dự án khả thi khi NPV > 0.",
    "IRR là nghiệm tỷ suất chiết khấu làm cho NPV = 0. Dự án khả thi khi IRR > WACC (Hurdle Rate).",
    "PI (Profitability Index) = Giá trị hiện tại dòng tiền tương lai / Vốn đầu tư ban đầu. Khả thi khi PI > 1.0.",
    "FCFF(t) = EBIT(t) x (1 - Tax Rate) + Khấu hao(t) - CapEx(t) - Delta NWC(t)."
  ],
  "pitfalls": [
    "Dùng Lợi nhuận kế toán (Net Income) thay vì Dòng tiền tự do (Free Cash Flow) để tính NPV/IRR, bỏ quên vốn lưu động bị chôn thêm.",
    "Tính trùng chi phí lãi vay vào cả dòng tiền dự án (trừ lãi vay) lẫn tỷ suất chiết khấu WACC.",
    "Quên tính chi phí cơ hội (ví dụ: dùng mặt bằng nhà xưởng đang có nhưng đáng lẽ cho thuê được tiền) hoặc tính nhầm chi phí chìm đã chi trước đó."
  ],
  "checklist": [
    "Mô hình thẩm định tài chính dự án CapEx (CapEx Appraisal Model) theo năm.",
    "Bảng tổng hợp các chỉ tiêu: NPV, IRR, MIRR, PI, Thời gian hoàn vốn giản đơn & chiết khấu.",
    "Bảng phân tích độ nhạy và 3 kịch bản (Base / Upside / Downside).",
    "Báo cáo tóm tắt khuyến nghị đầu tư trình Hội đồng quản trị (Investment Memo)."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
