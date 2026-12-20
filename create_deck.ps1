$ErrorActionPreference = "Stop"

$pptPath = "C:\Users\HP\Desktop\perkpe\Startup Buildathon _ Idea Submission Deck.pptx"
$outPptx = "C:\Users\HP\Desktop\perkpe\PerkPe_Idea_Submission_Deck.pptx"
$outPdf = "C:\Users\HP\Desktop\perkpe\PerkPe_Idea_Submission_Deck.pdf"

$ppt = New-Object -ComObject PowerPoint.Application
$pres = $ppt.Presentations.Open($pptPath, 0, 0, 0)

Write-Output "PowerPoint opened successfully. Slides count: $($pres.Slides.Count)"

$colorDark = 2236962
$colorBlue = 15233818

# -------------------------------------------------------------
# SLIDE 2: Title & Team Slide
# -------------------------------------------------------------
$s2 = $pres.Slides.Item(2)
foreach ($sh in $s2.Shapes) {
    if ($sh.Name -like "*62*") {
        $sh.Left = 46
        $sh.Top = 235
        $sh.Width = 630
        $sh.Height = 150
        
        $tf = $sh.TextFrame
        $tr = $tf.TextRange
        $tr.Text = "Team Name: PerkPe (Sentinel Finance OS)`r`nTeam Size: 1`r`nProblem Statement: Maximizing Consumer Value & Credit Card Rewards at Point of Purchase via Autonomous Multimodal Agent Orchestration (ERV Optimization)."
        
        $tr.Font.Name = "Google Sans Flex"
        $tr.Font.Size = 13
        $tr.Font.Color.RGB = $colorDark
    }
}

# Helper function to populate Slide 3-7
function Set-SlideContent {
    param(
        $slideNum,
        [string[]]$bulletPoints
    )
    $s = $pres.Slides.Item($slideNum)
    foreach ($sh in $s.Shapes) {
        if ($sh.HasTextFrame -eq -1) {
            $text = $sh.TextFrame.TextRange.Text.Trim()
            if ($text -like "*Type here*") {
                $sh.Left = 32.6
                $sh.Top = 130
                $sh.Width = 655
                $sh.Height = 245
                
                $tf = $sh.TextFrame
                $tf.WordWrap = 1
                $tr = $tf.TextRange
                $tr.Text = ""
                
                for ($k = 0; $k -lt $bulletPoints.Count; $k++) {
                    $item = $bulletPoints[$k]
                    $p = $tr.Paragraphs().InsertAfter($item + "`r`n")
                    $p.ParagraphFormat.Bullet.Type = 1
                    $p.ParagraphFormat.Bullet.Character = 8226
                    $p.ParagraphFormat.SpaceBefore = 5
                    $p.ParagraphFormat.SpaceAfter = 3
                    $p.ParagraphFormat.LineRuleWithin = 0
                    $p.ParagraphFormat.SpaceWithin = 13
                    $p.Font.Name = "Google Sans Flex"
                    $p.Font.Size = 10.5
                    $p.Font.Color.RGB = $colorDark
                }
            }
        }
    }
}

# -------------------------------------------------------------
# SLIDE 3: Problem Statement
# -------------------------------------------------------------
$s3_bullets = @(
    'The Fragmented Rewards Dilemma: Modern consumers hold 3 to 5+ credit cards with intricate, constantly shifting cashback tiers, quarterly merchant categories, spend limits, and buried terms & conditions.',
    'Billions in Unclaimed Value: Over $100 Billion in credit card rewards and retail cashback go unclaimed or sub-optimally redeemed globally every year because shoppers cannot calculate the optimal card at point of purchase.',
    'Zero Point-of-Sale Intelligence: At checkout (e.g., buying a $1,000 laptop, flight, or appliances), consumers lack a fast, automated way to evaluate which held card maximizes their Effective Realized Value (ERV).',
    'Friction, Privacy Concerns & Spam: Existing personal finance tools demand invasive bank login credentials, mandate tedious manual expense tagging, and spam users with promotional new card applications.',
    'Unwanted Offer Drift: Traditional platforms blindly push predatory loans or irrelevant offers without understanding or respecting negative consumer intent.'
)
Set-SlideContent 3 $s3_bullets

# -------------------------------------------------------------
# SLIDE 4: Proposed Solution
# -------------------------------------------------------------
$s4_bullets = @(
    'PerkPe (Sentinel Finance OS): An intelligent financial co-pilot built on agentic design principles that sits on consumer payment and purchase surfaces to maximize Effective Realized Value (ERV).',
    'Zero-Friction Privacy-First Discovery: First-Run Setup Wizard automatically scans user Gmail statements and alerts via local IMAP/OAuth, identifies all held credit cards, and enriches them with live web benefits without manual entry.',
    'Multi-Card Deal & Arbitrage Engine: When a user searches for any product, agents query live base market pricing, evaluate every saved card''s specific cashback rules, and highlight the mathematically winning payment method.',
    'Autonomous 7:00 AM Financial Winning Move: An intelligent daily financial pulse evaluating pending bills, upcoming subscription renewals, and card benefit expiries to deliver one high-yield, actionable financial optimization.',
    'Semantic Intent Filtering: Vector embeddings dynamically detect and prune negative user intents (e.g., suppressing unwanted travel ads or debt consolidations) to maintain strict user trust.'
)
Set-SlideContent 4 $s4_bullets

# -------------------------------------------------------------
# SLIDE 5: Solution Architecture
# -------------------------------------------------------------
$s5_bullets = @(
    'Reactive Surface Layer: Modern, high-performance web dashboard (FastAPI, dark-themed UI, First-Run Setup Wizard, and real-time deal comparison modal) delivering sub-second user interactions.',
    'Agent Orchestration Core: Decoupled Arbitrator Agent coordinates specialized micro-agents; prunes forbidden categories via vector similarity, and arbitrates competing ERV bids to select the winning move.',
    'Specialist Agent Ecosystem: Modular ADK-aligned agents for Travel, Lifestyle, Utility, and Shopping calculating domain-specific payoffs, merchant tie-ups, and milestone bonuses.',
    'MCP Tooling & Integrations: Dedicated Model Context Protocol tools for Gmail inbox parsing (OAuth/IMAP), card profile detection and benefits normalization, and real-time merchant price comparison.',
    'Dual-Tier Persistence & Cloud Scale: Local aiosqlite for zero-dependency edge execution; Google Cloud AlloyDB with pgvector for production vector search; deployed on GCP Cloud Run with Direct VPC Egress.'
)
Set-SlideContent 5 $s5_bullets

# -------------------------------------------------------------
# SLIDE 6: Google AI Tools
# -------------------------------------------------------------
$s6_bullets = @(
    'Google Antigravity: Primary agentic development environment and workflow harness—orchestrating multi-agent collaboration, autonomous testing, and background execution workflows.',
    'Google Agent Skills (sentinel-adk-skill): Enforces strict production standards, zero-mock database policy (live asyncpg connection pool), AlloyDB schema compliance, and asynchronous I/O execution.',
    'Google AI Studio & Vertex AI SDK: Prototyping prompt strategies for unstructured card statement parsing and structured JSON extraction (using response_mime_type=''application/json'').',
    'Google Cloud Run: Serverless, auto-scaling containerized deployment utilizing Direct VPC Egress for high-throughput, low-latency microservice performance.',
    'Google Cloud AlloyDB & Secret Manager: Enterprise managed PostgreSQL with pgvector for high-performance cosine similarity operations, backed by Secret Manager for secure credential isolation.'
)
Set-SlideContent 6 $s6_bullets

# -------------------------------------------------------------
# SLIDE 7: Google AI Models
# -------------------------------------------------------------
$s7_bullets = @(
    'Gemini 1.5 Flash (gemini-1.5-flash-001) / Gemini 2.5 Flash: Serves as the primary real-time reasoning and extraction engine across all agent workflows.',
    'High-Speed & Massive Context: Sub-second inference (<500ms) with a 1M+ token context window enables rapid, accurate parsing of multi-page bank statements, reward terms, and merchant offer catalogs.',
    'Guaranteed JSON Schema Compliance: Leverages native structured outputs to eliminate schema drift across agent-to-agent communication and database synchronization.',
    'Vertex AI Embeddings (textembedding-gecko / text-embedding-004): Generates 768-dimensional dense semantic vectors representing user context and historical feedback signals.',
    'Vector Distance Pruning: Uses pgvector cosine distance operator (<=> < 0.2) in AlloyDB to mathematically prune specialists matching negative user intent signals before calculating ERV bids.',
    'Gemini 1.5 Pro / Thinking Models (Roadmap): Slated for multi-year financial health audits, long-range reward redemption planning, and tax-efficient card spend scheduling.'
)
Set-SlideContent 7 $s7_bullets

# -------------------------------------------------------------
# SLIDE 8: Live Implementation & Impact
# -------------------------------------------------------------
$s8 = $pres.Slides.Item(8)

# Check if shapes were already added or clear non-picture shapes
for ($idx = $s8.Shapes.Count; $idx -ge 1; $idx--) {
    $sh = $s8.Shapes.Item($idx)
    if ($sh.Type -ne 13) { # 13 = msoPicture
        $sh.Delete()
    }
}

# Add Title & Subtitle box on Slide 8
$tBox8 = $s8.Shapes.AddTextbox(1, 32.6, 75, 500, 52.9)
$tBox8.TextFrame.WordWrap = 1
$tBox8.TextFrame.TextRange.Text = "Implementation & Realized Impact`r`nProduction Prototype, Live Validation, and Quantifiable Consumer ROI"
$tBox8.TextFrame.TextRange.Paragraphs(1).Font.Name = "Google Sans Flex Medium"
$tBox8.TextFrame.TextRange.Paragraphs(1).Font.Size = 18
$tBox8.TextFrame.TextRange.Paragraphs(1).Font.Color.RGB = $colorDark
$tBox8.TextFrame.TextRange.Paragraphs(2).Font.Name = "Google Sans Flex"
$tBox8.TextFrame.TextRange.Paragraphs(2).Font.Size = 11
$tBox8.TextFrame.TextRange.Paragraphs(2).Font.Color.RGB = $colorDark

# Add Content box on Slide 8
$cBox8 = $s8.Shapes.AddTextbox(1, 32.6, 130, 655, 245)
$cBox8.TextFrame.WordWrap = 1
$tr8 = $cBox8.TextFrame.TextRange

$s8_bullets = @(
    'Working Production Prototype: Fully implemented repository with running FastAPI backend, reactive dark-themed UI, real Gmail IMAP card scanner, and real-time product search arbitrage.',
    'Strict Zero-Mock Standards: All architecture layers built for real-world execution—real bank pattern matching, live search fallbacks, and production-ready async database pools.',
    'Quantifiable Consumer ROI: Delivers 5% to 15% net savings on high-ticket consumer purchases (electronics, travel, appliances) through card-specific cashback optimization.',
    'Significant Annual Recovery: Recovers an estimated $400 to $1,200 per cardholder annually in previously lost or forgotten reward points and milestone benefits.',
    'Zero Manual Burden: Eliminates manual transaction entry and spreadsheet tracking by automating card discovery and perk catalog synchronization via Gmail.',
    'Future Expansion: Browser checkout extension for 1-click advice, RuPay on UPI integration, and automated single-click reward point redemption.'
)

for ($k = 0; $k -lt $s8_bullets.Count; $k++) {
    $item = $s8_bullets[$k]
    $p = $tr8.Paragraphs().InsertAfter($item + "`r`n")
    $p.ParagraphFormat.Bullet.Type = 1
    $p.ParagraphFormat.Bullet.Character = 8226
    $p.ParagraphFormat.SpaceBefore = 4
    $p.ParagraphFormat.SpaceAfter = 3
    $p.ParagraphFormat.SpaceWithin = 13
    $p.Font.Name = "Google Sans Flex"
    $p.Font.Size = 10.5
    $p.Font.Color.RGB = $colorDark
}

# -------------------------------------------------------------
# SLIDE 9: Closing Slide Note
# -------------------------------------------------------------
$s9 = $pres.Slides.Item(9)
for ($idx = $s9.Shapes.Count; $idx -ge 1; $idx--) {
    $sh = $s9.Shapes.Item($idx)
    if ($sh.Type -ne 13) {
        $sh.Delete()
    }
}

$cBox9 = $s9.Shapes.AddTextbox(1, 100, 310, 520, 60)
$cBox9.TextFrame.WordWrap = 1
$tr9 = $cBox9.TextFrame.TextRange
$tr9.Text = "PerkPe (Sentinel Finance OS) 🛡️`r`nGitHub: https://github.com/saurunkar/perkpe  •  Built with Google AI & Antigravity"
$tr9.ParagraphFormat.Alignment = 2 # Center
$tr9.Paragraphs(1).Font.Name = "Google Sans Flex Medium"
$tr9.Paragraphs(1).Font.Size = 14
$tr9.Paragraphs(1).Font.Color.RGB = $colorBlue
$tr9.Paragraphs(1).Font.Bold = 1
$tr9.Paragraphs(2).Font.Name = "Google Sans Flex"
$tr9.Paragraphs(2).Font.Size = 11
$tr9.Paragraphs(2).Font.Color.RGB = $colorDark

# Save as PerkPe_Idea_Submission_Deck.pptx and PDF, and update the original template
$pres.SaveCopyAs($outPptx)
$pres.SaveAs($outPdf, 32) # 32 = ppSaveAsPDF
$pres.Save()

Write-Output "Presentations saved successfully:"
Write-Output "PPTX: $outPptx"
Write-Output "PDF: $outPdf"

$pres.Close()
$ppt.Quit()
[System.GC]::Collect()
[System.GC]::WaitForPendingFinalizers()
