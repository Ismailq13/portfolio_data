import streamlit as st
import pandas as pd
import numpy as np
from pathlib import Path

DATA = Path(__file__).resolve().parent.parent / "data" / "processed"

st.set_page_config(page_title="Retail Customer Analytics", layout="wide")


@st.cache_data
def muat():
    segmen = pd.read_parquet(DATA / "segmen.parquet")
    pred = pd.read_parquet(DATA / "prediksi.parquet")
    inv = pd.read_parquet(DATA / "invoices.parquet")
    cutoff = pd.Timestamp("2011-09-10")
    pertama = inv[inv["invoice_date"] < cutoff].groupby("customer_id")["invoice_date"].min()
    tenure = (cutoff - pred["customer_id"].map(pertama)).dt.days
    pred["nilai_90"] = pred["monetary"] / np.maximum(tenure, 90) * 90
    return segmen, pred, inv


def periode_sama(df, tahun):
    """Nota 1 Januari sampai 9 Desember pada tahun tertentu."""
    mulai = pd.Timestamp(f"{tahun}-01-01")
    akhir = pd.Timestamp(f"{tahun}-12-10")
    return df[(df["invoice_date"] >= mulai) & (df["invoice_date"] < akhir)]


def persen_vs_py(sekarang, lalu):
    return (sekarang - lalu) / abs(lalu) if lalu else 0.0


segmen, pred, inv = muat()

# ---------- Judul ----------
st.title("Retail Customer Analytics")
st.caption("Data: Online Retail II (UCI), nota pelanggan terdaftar. "
           "Perbandingan memakai periode yang sama: 1 Januari–9 Desember 2011 vs 2010.")

# ---------- Baris 1: kartu KPI dengan pembanding tahun lalu ----------
ini = periode_sama(inv, 2011)
lalu = periode_sama(inv, 2010)

kpi = [
    ("Penjualan 2011", ini["revenue"].sum(), lalu["revenue"].sum(), "£{:,.0f}"),
    ("Jumlah nota", ini["invoice"].nunique(), lalu["invoice"].nunique(), "{:,.0f}"),
    ("Pelanggan aktif", ini["customer_id"].nunique(), lalu["customer_id"].nunique(), "{:,.0f}"),
    ("Rata-rata per nota",
     ini["revenue"].sum() / max(ini["invoice"].nunique(), 1),
     lalu["revenue"].sum() / max(lalu["invoice"].nunique(), 1), "£{:,.0f}"),
]

kolom_kpi = st.columns(4, gap="medium")
for kol, (judul, sekarang, sebelumnya, fmt) in zip(kolom_kpi, kpi):
    with kol.container(border=True):
        st.metric(judul, fmt.format(sekarang),
                  delta=f"{persen_vs_py(sekarang, sebelumnya):+.1%} vs PY")

# ---------- Baris 2: tren ----------
with st.container(border=True):
    st.subheader("Penjualan memuncak menjelang akhir tahun")
    bulanan = (inv.set_index("invoice_date")["revenue"]
                  .resample("MS").sum()
                  .rename("Penjualan (£)"))
    st.line_chart(bulanan)
    st.caption("Desember 2011 hanya sampai tanggal 9, jadi titik terakhir tampak turun.")

# ---------- Baris 3: rincian segmen dan simulasi ----------
kiri, kanan = st.columns([2, 3], gap="medium")

with kiri.container(border=True):
    ringkas = (segmen.groupby("nama_segmen")
                     .agg(pelanggan=("customer_id", "size"), penjualan=("monetary", "sum"))
                     .sort_values("penjualan", ascending=False))
    teratas = ringkas.index[0]
    porsi = ringkas["penjualan"].iloc[0] / ringkas["penjualan"].sum()
    st.subheader(f"Segmen {teratas} menyumbang {porsi:.0%} penjualan")
    st.bar_chart(ringkas["penjualan"], horizontal=True)
    st.dataframe(ringkas.style.format({"penjualan": "£{:,.0f}", "pelanggan": "{:,}"})
                            .background_gradient(subset=["penjualan"], cmap="Blues"),
                 use_container_width=True)

with kanan.container(border=True):
    st.subheader("Simulasi kampanye retensi")
    atur, hasil_kol = st.columns([1, 2], gap="medium")
    with atur:
        batas = st.slider("Batas peluang 'berisiko'", 0.1, 0.5, 0.3, 0.05)
        biaya = st.number_input("Biaya per pelanggan (£)", 0.0, 50.0, 2.0)
        sukses_min, sukses_max = st.slider("Tambahan yang kembali (%)", 0, 30, (5, 15))

    berisiko = pred[pred["peluang_kembali"] < batas]
    rng = np.random.default_rng(42)
    hasil = []
    for i in range(5_000):
        k = rng.binomial(len(berisiko), rng.uniform(sukses_min, sukses_max) / 100)
        hasil.append(rng.choice(berisiko["nilai_90"].values, k).sum() - biaya * len(berisiko))
    hasil = np.array(hasil)

    with hasil_kol:
        k1, k2, k3 = st.columns(3)
        k1.metric("Pelanggan dihubungi", f"{len(berisiko):,}")
        k2.metric("Rata-rata untung", f"£{hasil.mean():,.0f}")
        k3.metric("Peluang rugi", f"{(hasil < 0).mean():.1%}")
        st.bar_chart(np.histogram(hasil, bins=40)[0])
        st.caption("Sebaran untung bersih dari 5.000 skenario acak.")