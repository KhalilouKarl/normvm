-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

namespace NormVM.BgbDeadlines

structure DateYMD where
  year : Int
  month : Int
  day : Int
  deriving Repr, DecidableEq, BEq

inductive FristKind where
  | ereignis187Abs1
  | beginn187Abs2
  deriving Repr, DecidableEq, BEq

inductive LegalActKind where
  | declaration193
  | ageThresholdNo193
  deriving Repr, DecidableEq, BEq

structure BgbInput where
  startYear : Int
  startMonth : Int
  startDay : Int
  addMonths : Int
  extraHalfMonth : Bool
  extMonths : Int
  noncontigMonths : Int
  noncontigYears : Int
  fristKind : FristKind
  actKind : LegalActKind
  holidayMask : Int
  deriving Repr, DecidableEq, BEq

structure BgbOutput where
  baseYear : Int
  baseMonth : Int
  baseDay : Int
  extYear : Int
  extMonth : Int
  extDay : Int
  finalYear : Int
  finalMonth : Int
  finalDay : Int
  noncontigDays : Int
  deriving Repr, DecidableEq, BEq

def isLeapYear (y : Int) : Bool :=
  (y.emod 4 == 0 && y.emod 100 != 0) || (y.emod 400 == 0)

def daysInMonth (y m : Int) : Int :=
  match m with
  | 1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
  | 4 | 6 | 9 | 11 => 30
  | 2 => if isLeapYear y then 29 else 28
  | _ => 30

def daysFromCivil (y m d : Int) : Int :=
  let y' := if m ≤ 2 then y - 1 else y
  let era := Int.ediv y' 400
  let yoe := y' - era * 400
  let mAdj := m + (if m > 2 then -3 else 9)
  let doy := Int.ediv (153 * mAdj + 2) 5 + d - 1
  let doe := yoe * 365 + Int.ediv yoe 4 - Int.ediv yoe 100 + doy
  era * 146097 + doe - 719468

def civilFromDays (z : Int) : DateYMD :=
  let z' := z + 719468
  let era := Int.ediv z' 146097
  let doe := z' - era * 146097
  let yoe := Int.ediv (doe - Int.ediv doe 1460 + Int.ediv doe 36524 - Int.ediv doe 146096) 365
  let y := yoe + era * 400
  let doy := doe - (365 * yoe + Int.ediv yoe 4 - Int.ediv yoe 100)
  let mp := Int.ediv (5 * doy + 2) 153
  let d := doy - Int.ediv (153 * mp + 2) 5 + 1
  let m := mp + (if mp < 10 then 3 else -9)
  let yFinal := y + (if m ≤ 2 then 1 else 0)
  { year := yFinal, month := m, day := d }

def addDays (d : DateYMD) (delta : Int) : DateYMD :=
  civilFromDays (daysFromCivil d.year d.month d.day + delta)

def weekdaySun0 (d : DateYMD) : Int :=
  Int.emod (daysFromCivil d.year d.month d.day + 4) 7

def addMonthsClamped (d : DateYMD) (months : Int) : DateYMD :=
  let totalM := d.year * 12 + (d.month - 1) + max 0 months
  let ty := Int.ediv totalM 12
  let tm := Int.emod totalM 12 + 1
  let td := min d.day (daysInMonth ty tm)
  { year := ty, month := tm, day := td }

private def isWorkdayAt (d : DateYMD) (holidayMask : Int) (offset : Nat) : Bool :=
  let cand := addDays d (Int.ofNat offset)
  let wd := weekdaySun0 cand
  let isHol :=
    if offset < 8 then
      (Int.ediv holidayMask (Int.ofNat (2 ^ offset))).emod 2 == 1
    else
      false
  wd != 0 && wd != 6 && !isHol

def bgb188Months (start : DateYMD) (addMonths : Int) (fristKind : FristKind) : DateYMD :=
  match fristKind with
  | .beginn187Abs2 =>
      if addMonths > 0 then
        if start.day == 1 then
          addDays (addMonthsClamped start addMonths) (-1)
        else
          addMonthsClamped { start with day := start.day - 1 } addMonths
      else
        start
  | .ereignis187Abs1 =>
      addMonthsClamped start addMonths

def bgb192MonthMarker (y m marker : Int) : Option DateYMD :=
  if marker == 0 then
    some { year := y, month := m, day := 1 }
  else if marker == 1 then
    some { year := y, month := m, day := 15 }
  else if marker == 2 then
    some { year := y, month := m, day := daysInMonth y m }
  else
    none

def bgb193Shift (d : DateYMD) (actKind : LegalActKind) (holidayMask : Int) : DateYMD :=
  match actKind with
  | .ageThresholdNo193 => d
  | .declaration193 =>
      if isWorkdayAt d holidayMask 0 then d
      else if isWorkdayAt d holidayMask 1 then addDays d 1
      else if isWorkdayAt d holidayMask 2 then addDays d 2
      else if isWorkdayAt d holidayMask 3 then addDays d 3
      else if isWorkdayAt d holidayMask 4 then addDays d 4
      else if isWorkdayAt d holidayMask 5 then addDays d 5
      else if isWorkdayAt d holidayMask 6 then addDays d 6
      else if isWorkdayAt d holidayMask 7 then addDays d 7
      else if isWorkdayAt d holidayMask 8 then addDays d 8
      else if isWorkdayAt d holidayMask 9 then addDays d 9
      else addDays d 10

def bgb191Noncontiguous (noncontigMonths noncontigYears : Int) : Int :=
  max 0 noncontigMonths * 30 + max 0 noncontigYears * 365

def evalBgbDeadline (inp : BgbInput) : BgbOutput :=
  let startDate : DateYMD :=
    { year := inp.startYear, month := inp.startMonth, day := inp.startDay }
  let afterFrist := bgb188Months startDate inp.addMonths inp.fristKind
  let baseDate :=
    if inp.extraHalfMonth then addDays afterFrist 15 else afterFrist
  let extDate :=
    if inp.extMonths > 0 then addMonthsClamped baseDate inp.extMonths else baseDate
  let finDate := bgb193Shift extDate inp.actKind inp.holidayMask
  let noncontig := bgb191Noncontiguous inp.noncontigMonths inp.noncontigYears
  { baseYear := baseDate.year
    baseMonth := baseDate.month
    baseDay := baseDate.day
    extYear := extDate.year
    extMonth := extDate.month
    extDay := extDate.day
    finalYear := finDate.year
    finalMonth := finDate.month
    finalDay := finDate.day
    noncontigDays := noncontig }

private theorem ediv_bounds (x k : Int) (hk : 0 < k) :
    k * Int.ediv x k ≤ x ∧ x < k * Int.ediv x k + k := by
  have h1 : k * Int.ediv x k + Int.emod x k = x := Int.ediv_add_emod x k
  have h2 : 0 ≤ Int.emod x k := Int.emod_nonneg x (Int.ne_of_gt hk)
  have h3 : Int.emod x k < k := Int.emod_lt_of_pos x hk
  omega

private theorem doy_bounds (doe : Int) (hdoe : 0 ≤ doe ∧ doe < 146097) :
    let numYoe := doe - Int.ediv doe 1460 + Int.ediv doe 36524 - Int.ediv doe 146096
    let yoe := Int.ediv numYoe 365
    let doy := doe - (365 * yoe + Int.ediv yoe 4 - Int.ediv yoe 100)
    0 ≤ doy ∧ doy < 366 := by
  intro numYoe yoe doy
  have hb1 := ediv_bounds doe 1460 (by omega)
  have hb2 := ediv_bounds doe 36524 (by omega)
  have hb3 := ediv_bounds doe 146096 (by omega)
  have hb4 := ediv_bounds numYoe 365 (by omega)
  have hyoe : 0 ≤ yoe ∧ yoe < 400 := by omega
  have hb5 := ediv_bounds yoe 4 (by omega)
  have hb6 := ediv_bounds yoe 100 (by omega)
  have h1 : Int.ediv yoe 100 ≤ Int.ediv doe 36524 := by omega
  have h2 : Int.ediv yoe 4 ≤ Int.ediv doe 1460 := by omega
  have h3 : Int.ediv doe 1460 - Int.ediv yoe 4 ≤ 1 := by omega
  have h4 : Int.ediv doe 36524 - Int.ediv yoe 100 ≤ 1 := by omega
  omega

private theorem daysFromCivil_civilFromDays (z : Int) :
    let dt := civilFromDays z
    daysFromCivil dt.year dt.month dt.day = z := by
  intro dt
  let z' := z + 719468
  let era := Int.ediv z' 146097
  let doe := z' - era * 146097
  have hb0 := ediv_bounds z' 146097 (by omega)
  have hdoe : 0 ≤ doe ∧ doe < 146097 := by omega
  let numYoe := doe - Int.ediv doe 1460 + Int.ediv doe 36524 - Int.ediv doe 146096
  let yoe := Int.ediv numYoe 365
  have hb1 := ediv_bounds doe 1460 (by omega)
  have hb2 := ediv_bounds doe 36524 (by omega)
  have hb3 := ediv_bounds doe 146096 (by omega)
  have hb4 := ediv_bounds numYoe 365 (by omega)
  have hyoe : 0 ≤ yoe ∧ yoe < 400 := by omega
  let doy := doe - (365 * yoe + Int.ediv yoe 4 - Int.ediv yoe 100)
  have hdoy : 0 ≤ doy ∧ doy < 366 := doy_bounds doe hdoe
  let mp := Int.ediv (5 * doy + 2) 153
  have hb7 := ediv_bounds (5 * doy + 2) 153 (by omega)
  have hmp : 0 ≤ mp ∧ mp < 12 := by omega
  let d := doy - Int.ediv (153 * mp + 2) 5 + 1
  let m := mp + (if mp < 10 then 3 else -9)
  let yFinal := yoe + era * 400 + (if m ≤ 2 then 1 else 0)
  have hdt : dt = { year := yFinal, month := m, day := d } := rfl
  rw [hdt]
  dsimp [daysFromCivil]
  have hy' : (if m ≤ 2 then yFinal - 1 else yFinal) = era * 400 + yoe := by
    dsimp [yFinal]; split <;> omega
  rw [hy']
  have hb8 := ediv_bounds (era * 400 + yoe) 400 (by omega)
  have hera' : Int.ediv (era * 400 + yoe) 400 = era := by omega
  rw [hera']
  have hmAdj : m + (if m > 2 then -3 else 9) = mp := by
    dsimp [m]; split <;> omega
  rw [hmAdj]
  have hdoy_back : Int.ediv (153 * mp + 2) 5 + d - 1 = doy := by
    dsimp [d]; omega
  rw [hdoy_back]
  have hsimp : era * 400 + yoe - era * 400 = yoe := by omega
  rw [hsimp]
  omega

private theorem weekdaySun0_addDays (d : DateYMD) (delta : Int) :
    weekdaySun0 (addDays d delta) = Int.emod (daysFromCivil d.year d.month d.day + delta + 4) 7 := by
  dsimp [weekdaySun0, addDays]
  rw [daysFromCivil_civilFromDays]

private theorem isWorkdayAt_true_wd {d : DateYMD} {mask : Int} {off : Nat}
    (h : isWorkdayAt d mask off = true) :
    weekdaySun0 (addDays d (Int.ofNat off)) ≠ 0 ∧
    weekdaySun0 (addDays d (Int.ofNat off)) ≠ 6 := by
  dsimp [isWorkdayAt] at h
  simp only [Bool.and_eq_true, bne_iff_ne, ne_eq] at h
  exact ⟨h.1.1, h.1.2⟩

private theorem isWorkdayAt_false_ge8 {d : DateYMD} {mask : Int} {off : Nat}
    (hoff : 8 ≤ off) (h : isWorkdayAt d mask off = false) :
    weekdaySun0 (addDays d (Int.ofNat off)) = 0 ∨
    weekdaySun0 (addDays d (Int.ofNat off)) = 6 := by
  dsimp [isWorkdayAt] at h
  have hnot : ¬ (off < 8) := by omega
  simp only [hnot, ↓reduceIte, Bool.not_false, Bool.and_true, Bool.and_eq_false_iff,
    bne_eq_false_iff_eq] at h
  exact h

theorem bgb_193_never_shifts_age :
    ∀ d mask, bgb193Shift d .ageThresholdNo193 mask = d := by
  intro d mask
  rfl

theorem bgb_189_2_jan31_2026_order_matters :
    (evalBgbDeadline
      { startYear := 2026
        startMonth := 1
        startDay := 31
        addMonths := 1
        extraHalfMonth := true
        extMonths := 0
        noncontigMonths := 0
        noncontigYears := 0
        fristKind := .ereignis187Abs1
        actKind := .declaration193
        holidayMask := 0 }).finalDay = 16 := by
  decide

theorem bgb_191_noncontiguous_monotone :
    ∀ m1 m2 y1 y2, 0 ≤ m1 → m1 ≤ m2 → 0 ≤ y1 → y1 ≤ y2 →
      bgb191Noncontiguous m1 y1 ≤ bgb191Noncontiguous m2 y2 := by
  intro m1 m2 y1 y2 hm1 hm12 hy1 hy12
  simp [bgb191Noncontiguous]
  omega

theorem bgb_188_leapling_2008_feb29_turns_18 :
    evalBgbDeadline
      { startYear := 2008
        startMonth := 2
        startDay := 29
        addMonths := 216
        extraHalfMonth := false
        extMonths := 0
        noncontigMonths := 0
        noncontigYears := 0
        fristKind := .beginn187Abs2
        actKind := .ageThresholdNo193
        holidayMask := 0 }
    =
      { baseYear := 2026
        baseMonth := 2
        baseDay := 28
        extYear := 2026
        extMonth := 2
        extDay := 28
        finalYear := 2026
        finalMonth := 2
        finalDay := 28
        noncontigDays := 0 } := by
  decide

theorem bgb_leap_centuries_exact :
    isLeapYear 1900 = false ∧
    isLeapYear 2000 = true ∧
    isLeapYear 2100 = false ∧
    isLeapYear 2400 = true := by
  decide

theorem bgb_192_markers_exact :
    bgb192MonthMarker 2026 2 0 = some { year := 2026, month := 2, day := 1 } ∧
    bgb192MonthMarker 2026 2 1 = some { year := 2026, month := 2, day := 15 } ∧
    bgb192MonthMarker 2026 2 2 = some { year := 2026, month := 2, day := 28 } ∧
    bgb192MonthMarker 2024 2 2 = some { year := 2024, month := 2, day := 29 } ∧
    bgb192MonthMarker 2026 2 3 = none := by
  decide

theorem bgb_193_all_holidays_never_weekend :
    let out := evalBgbDeadline
      { startYear := 2026
        startMonth := 4
        startDay := 4
        addMonths := 0
        extraHalfMonth := false
        extMonths := 0
        noncontigMonths := 0
        noncontigYears := 0
        fristKind := .ereignis187Abs1
        actKind := .declaration193
        holidayMask := 255 }
    let fin : DateYMD := { year := out.finalYear, month := out.finalMonth, day := out.finalDay }
    out.finalYear = 2026 ∧ out.finalMonth = 4 ∧ out.finalDay = 13 ∧
      weekdaySun0 fin ≠ 0 ∧ weekdaySun0 fin ≠ 6 := by
  decide

theorem bgb_193_always_workday :
    ∀ d mask,
      let r := bgb193Shift d .declaration193 mask
      weekdaySun0 r ≠ 0 ∧ weekdaySun0 r ≠ 6 := by
  intro d mask
  dsimp [bgb193Shift]
  by_cases h0 : isWorkdayAt d mask 0
  · simp only [h0, ↓reduceIte]
    have hwd := isWorkdayAt_true_wd h0
    have heq : weekdaySun0 (addDays d (Int.ofNat 0)) = weekdaySun0 d := by
      rw [weekdaySun0_addDays]
      dsimp [weekdaySun0]
      change Int.emod (daysFromCivil d.year d.month d.day + 0 + 4) 7 = _
      rw [Int.add_zero]
    rwa [← heq]
  · simp only [h0, Bool.false_eq_true, ↓reduceIte]
    by_cases h1 : isWorkdayAt d mask 1
    · simp only [h1, ↓reduceIte]; exact isWorkdayAt_true_wd h1
    · simp only [h1, Bool.false_eq_true, ↓reduceIte]
      by_cases h2 : isWorkdayAt d mask 2
      · simp only [h2, ↓reduceIte]; exact isWorkdayAt_true_wd h2
      · simp only [h2, Bool.false_eq_true, ↓reduceIte]
        by_cases h3 : isWorkdayAt d mask 3
        · simp only [h3, ↓reduceIte]; exact isWorkdayAt_true_wd h3
        · simp only [h3, Bool.false_eq_true, ↓reduceIte]
          by_cases h4 : isWorkdayAt d mask 4
          · simp only [h4, ↓reduceIte]; exact isWorkdayAt_true_wd h4
          · simp only [h4, Bool.false_eq_true, ↓reduceIte]
            by_cases h5 : isWorkdayAt d mask 5
            · simp only [h5, ↓reduceIte]; exact isWorkdayAt_true_wd h5
            · simp only [h5, Bool.false_eq_true, ↓reduceIte]
              by_cases h6 : isWorkdayAt d mask 6
              · simp only [h6, ↓reduceIte]; exact isWorkdayAt_true_wd h6
              · simp only [h6, Bool.false_eq_true, ↓reduceIte]
                by_cases h7 : isWorkdayAt d mask 7
                · simp only [h7, ↓reduceIte]; exact isWorkdayAt_true_wd h7
                · simp only [h7, Bool.false_eq_true, ↓reduceIte]
                  by_cases h8 : isWorkdayAt d mask 8
                  · simp only [h8, ↓reduceIte]; exact isWorkdayAt_true_wd h8
                  · simp only [h8, Bool.false_eq_true, ↓reduceIte]
                    by_cases h9 : isWorkdayAt d mask 9
                    · simp only [h9, ↓reduceIte]; exact isWorkdayAt_true_wd h9
                    · simp only [h9, Bool.false_eq_true, ↓reduceIte]
                      have hf8 : isWorkdayAt d mask 8 = false := Bool.eq_false_iff.mpr h8
                      have hf9 : isWorkdayAt d mask 9 = false := Bool.eq_false_iff.mpr h9
                      have hw8 := isWorkdayAt_false_ge8 (by omega) hf8
                      have hw9 := isWorkdayAt_false_ge8 (by omega) hf9
                      rw [weekdaySun0_addDays] at hw8 hw9 ⊢
                      change Int.emod (daysFromCivil d.year d.month d.day + 8 + 4) 7 = 0 ∨
                        Int.emod (daysFromCivil d.year d.month d.day + 8 + 4) 7 = 6 at hw8
                      change Int.emod (daysFromCivil d.year d.month d.day + 9 + 4) 7 = 0 ∨
                        Int.emod (daysFromCivil d.year d.month d.day + 9 + 4) 7 = 6 at hw9
                      have h8' : daysFromCivil d.year d.month d.day + 8 + 4 = daysFromCivil d.year d.month d.day + 12 := by omega
                      have h9' : daysFromCivil d.year d.month d.day + 9 + 4 = daysFromCivil d.year d.month d.day + 13 := by omega
                      have h10' : daysFromCivil d.year d.month d.day + 10 + 4 = daysFromCivil d.year d.month d.day + 14 := by omega
                      rw [h8'] at hw8
                      rw [h9'] at hw9
                      rw [h10']
                      have he : ∀ x : Int, Int.emod x 7 = x % 7 := fun _ => rfl
                      simp only [he] at hw8 hw9 ⊢
                      omega

end NormVM.BgbDeadlines
