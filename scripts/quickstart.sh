#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="235"
SKILL_SLUG="fin-capex-npv-irr-appraisal"
REPO_URL="https://github.com/vbc-official/fin-capex-npv-irr-appraisal.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Tổng mức đầu tư ban đầu (CapEx)" "Chi phí mua sắm thiết bị, xây lắp, lắp đặt, cấp phép, chi phí vốn lưu động ban đầu (Initial Working Capital)."
  printf '  - %s: %s\n' "Vòng đời dự án & Khấu hao" "Số năm khai thác kinh tế của dự án và thời gian khấu hao tài sản theo quy định."
  printf '  - %s: %s\n' "Dự báo dòng tiền hoạt động" "Doanh thu tăng thêm (hoặc chi phí tiết kiệm được), chi phí vận hành hằng năm và nhu cầu vốn lưu động tăng thêm."
  printf '  - %s: %s\n' "Chi phí sử dụng vốn (WACC / Hurdle Rate)" "Tỷ suất sinh lời tối thiểu kỳ vọng của dự án dựa trên cấu trúc vốn vay và vốn chủ sở hữu."
  printf '  - %s: %s\n' "Giá trị thanh lý cuối kỳ" "Giá trị thu hồi dự kiến của tài sản và vốn lưu động khi kết thúc vòng đời dự án."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Mô hình thẩm định tài chính dự án CapEx (CapEx Appraisal Model) theo năm."
  printf '%s\n' "2. [ ] Bảng tổng hợp các chỉ tiêu: NPV, IRR, MIRR, PI, Thời gian hoàn vốn giản đơn & chiết khấu."
  printf '%s\n' "3. [ ] Bảng phân tích độ nhạy và 3 kịch bản (Base / Upside / Downside)."
  printf '%s\n' "4. [ ] Báo cáo tóm tắt khuyến nghị đầu tư trình Hội đồng quản trị (Investment Memo)."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
