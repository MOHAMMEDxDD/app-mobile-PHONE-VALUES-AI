"""Cleaning functions (pure, testable)."""
import numpy as np
import pandas as pd
from .config import CATEGORICAL, NUMERIC, TARGET, VALID_RANGES


def load_raw(path) -> pd.DataFrame:
    df = pd.read_csv(path)
    df.columns = [c.strip() for c in df.columns]
    return df


def inspect(df: pd.DataFrame) -> dict:
    return {
        "rows": int(len(df)),
        "columns": list(df.columns),
        "dtypes": {c: str(t) for c, t in df.dtypes.items()},
        "missing": {c: int(v) for c, v in df.isna().sum().items()},
        "duplicates": int(df.duplicated().sum()),
    }


def standardise_text(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()
    for c in CATEGORICAL:
        df[c] = df[c].astype(str).str.strip()
    df["os"] = df["os"].replace({"android": "Android", "ios": "iOS", "windows": "Windows"})
    for c in ("4g", "5g"):
        df[c] = df[c].str.lower().map({"yes": "yes", "no": "no"})
    return df


def flag_invalid(df: pd.DataFrame) -> pd.DataFrame:
    """Return a boolean frame: True where a value is outside its plausible range."""
    flags = pd.DataFrame(False, index=df.index, columns=list(VALID_RANGES))
    for col, (lo, hi) in VALID_RANGES.items():
        s = df[col]
        flags[col] = s.notna() & ((s < lo) | (s > hi))
    return flags


def set_invalid_to_nan(df: pd.DataFrame):
    """Invalid values become NaN (they are never 'repaired' by guessing);
    imputation happens later, inside the ML pipeline, on training data only."""
    flags = flag_invalid(df)
    out = df.copy()
    for col in flags:
        out.loc[flags[col], col] = np.nan
    return out, flags.sum().to_dict()


def outlier_report(df: pd.DataFrame) -> dict:
    """IQR-based outlier counts. Outliers are REPORTED, not removed: they are
    real devices (tablets, large batteries) and tree models are robust to them."""
    rep = {}
    for c in NUMERIC + [TARGET]:
        s = df[c].dropna()
        q1, q3 = s.quantile([.25, .75])
        iqr = q3 - q1
        lo, hi = q1 - 1.5 * iqr, q3 + 1.5 * iqr
        rep[c] = {"lower": float(lo), "upper": float(hi),
                  "n_outliers": int(((s < lo) | (s > hi)).sum())}
    return rep


def clean(df: pd.DataFrame):
    df = standardise_text(df)
    n0 = len(df)
    df = df.drop_duplicates().reset_index(drop=True)
    dups = n0 - len(df)
    df = df.dropna(subset=[TARGET])  # rows without target are useless
    df, invalid = set_invalid_to_nan(df)
    info = {"duplicates_removed": int(dups), "invalid_values_set_to_nan": {k: int(v) for k, v in invalid.items()}}
    return df.reset_index(drop=True), info
