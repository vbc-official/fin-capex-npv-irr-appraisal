import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
