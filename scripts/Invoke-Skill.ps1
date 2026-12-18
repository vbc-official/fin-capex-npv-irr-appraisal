<#
.SYNOPSIS
PowerShell runner for standalone skill repository fin-capex-npv-irr-appraisal.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fin-capex-npv-irr-appraisal'
)

$ErrorActionPreference = 'Stop'
$SkillId = '235'
$SkillSlug = 'fin-capex-npv-irr-appraisal'
$RepoUrl = 'https://github.com/vbc-official/fin-capex-npv-irr-appraisal.git'

$RequiredInputs = @(
    @{ Field = 'Tổng mức đầu tư ban đầu (CapEx)'; Detail = 'Chi phí mua sắm thiết bị, xây lắp, lắp đặt, cấp phép, chi phí vốn lưu động ban đầu (Initial Working Capital).' },
    @{ Field = 'Vòng đời dự án & Khấu hao'; Detail = 'Số năm khai thác kinh tế của dự án và thời gian khấu hao tài sản theo quy định.' },
    @{ Field = 'Dự báo dòng tiền hoạt động'; Detail = 'Doanh thu tăng thêm (hoặc chi phí tiết kiệm được), chi phí vận hành hằng năm và nhu cầu vốn lưu động tăng thêm.' },
    @{ Field = 'Chi phí sử dụng vốn (WACC / Hurdle Rate)'; Detail = 'Tỷ suất sinh lời tối thiểu kỳ vọng của dự án dựa trên cấu trúc vốn vay và vốn chủ sở hữu.' },
    @{ Field = 'Giá trị thanh lý cuối kỳ'; Detail = 'Giá trị thu hồi dự kiến của tài sản và vốn lưu động khi kết thúc vòng đời dự án.' }
)
$Checklist = @(
    'Mô hình thẩm định tài chính dự án CapEx (CapEx Appraisal Model) theo năm.',
    'Bảng tổng hợp các chỉ tiêu: NPV, IRR, MIRR, PI, Thời gian hoàn vốn giản đơn & chiết khấu.',
    'Bảng phân tích độ nhạy và 3 kịch bản (Base / Upside / Downside).',
    'Báo cáo tóm tắt khuyến nghị đầu tư trình Hội đồng quản trị (Investment Memo).'
)

$WorkflowSteps = @(
    @{ Step = 'Xác định dòng tiền tăng thêm (Incremental Cash Flows) của dự án'; Actions = @('Chỉ tính các dòng tiền phát sinh thêm do dự án mang lại (bỏ qua chi phí chìm - Sunk Costs, nhưng tính chi phí cơ hội của tài sản đang có).', 'Tách riêng năm 0 (Chi đầu tư CapEx + Vốn lưu động ban đầu) và các năm vận hành (từ năm 1 đến năm N).') },
    @{ Step = 'Tính Dòng tiền tự do của dự án (Project Free Cash Flow)'; Actions = @('Tính Lợi nhuận hoạt động sau thuế (NOPAT = EBIT x (1 - Thuế suất TNDN)), cộng lại Khấu hao (vì là chi phí không bằng tiền).', 'Trừ đi CapEx bổ sung trong kỳ và Mức tăng vốn lưu động ròng (Delta NWC); cộng lại giá trị thanh lý và thu hồi NWC ở năm cuối.') },
    @{ Step = 'Xác định Tỷ suất chiết khấu (WACC / Hurdle Rate)'; Actions = @('Tính WACC dựa trên tỷ trọng Nợ vay (sau lá chắn thuế) và Vốn chủ sở hữu, có cộng thêm phần bù rủi ro dự án mới nếu cần.', 'Thiết lập ngưỡng Hurdle Rate tối thiểu của doanh nghiệp để làm chuẩn so sánh.') },
    @{ Step = 'Tính các chỉ tiêu thẩm định NPV, IRR, MIRR, PI và Payback'; Actions = @('Tính Giá trị hiện tại ròng (NPV), Tỷ suất hoàn vốn nội bộ (IRR), MIRR (khắc phục nhược điểm tái đầu tư của IRR) và Chỉ số sinh lời (PI).', 'Tính Thời gian hoàn vốn thông thường (Payback) và Thời gian hoàn vốn có chiết khấu (Discounted Payback).') },
    @{ Step = 'Phân tích kịch bản, độ nhạy và ra khuyến nghị đầu tư'; Actions = @('Chạy 3 kịch bản (Tốt - Cơ sở - Xấu) và tìm điểm hòa vốn tài chính (NPV = 0) đối với doanh thu hoặc chi phí đầu tư.', 'Đưa ra kết luận rõ ràng: Chấp nhận, Từ chối hoặc Điều chỉnh quy mô/giai đoạn đầu tư (Phased CapEx).') }
)
$Rules = @(
    'NPV = Tổng [FCFF(t) / (1 + WACC)^t] (t từ 0 đến N). Dự án khả thi khi NPV > 0.',
    'IRR là nghiệm tỷ suất chiết khấu làm cho NPV = 0. Dự án khả thi khi IRR > WACC (Hurdle Rate).',
    'PI (Profitability Index) = Giá trị hiện tại dòng tiền tương lai / Vốn đầu tư ban đầu. Khả thi khi PI > 1.0.',
    'FCFF(t) = EBIT(t) x (1 - Tax Rate) + Khấu hao(t) - CapEx(t) - Delta NWC(t).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Thẩm định dự án đầu tư CapEx bằng NPV, IRR và thời gian hoàn vốn'
            Category = 'Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
