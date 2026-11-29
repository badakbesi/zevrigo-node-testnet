import { useState } from 'react';
import { Check, Copy, KeyRound } from 'lucide-react';
import { TEKS } from '../../lib/i18n';
import { useAppStore } from '../../lib/store';
import { useVpsStore } from '../../lib/storeVps';
import { Button, Card } from '../ui';
import { AreaTeks, Baris, Konfirmasi } from './Formulir';

type JenisKonfirmasi = 'cabut' | 'hapus' | null;

/** VPS dan sidik kunci, login password, ekspor data VPS (pindah HP), cabut akses, hapus data dari HP. */
export function KartuAkses() {
  const info = useVpsStore((s) => s.info);
  const status = useVpsStore((s) => s.status);
  const sibuk = useVpsStore((s) => s.sibuk);
  const teksEkspor = useVpsStore((s) => s.teksEkspor);
  const amankan = useVpsStore((s) => s.amankan);
  const ekspor = useVpsStore((s) => s.ekspor);
  const tutupEkspor = useVpsStore((s) => s.tutupEkspor);
  const cabutAkses = useVpsStore((s) => s.cabutAkses);
  const lupakan = useVpsStore((s) => s.lupakan);
  const salinTeks = useAppStore((s) => s.salinTeks);
  const bahasa = useAppStore((s) => s.bahasa);
  const t = TEKS[bahasa];
  const [konfirmasi, setKonfirmasi] = useState<JenisKonfirmasi>(null);
  const [tersalin, setTersalin] = useState(false);

  const loginMati = status ? status.loginPassword === 'no' : info?.amankanSelesai === true;
  const nonaktif = sibuk !== null;

  async function salin(teks: string): Promise<void> {
    await salinTeks(teks);
    setTersalin(true);
    setTimeout(() => setTersalin(false), 1800);
  }

  return (
    <Card className="space-y-3">
      <div className="flex items-center gap-2">
        <KeyRound aria-hidden="true" className="w-4 h-4 text-slate-500" />
        <h2 className="text-base font-semibold">{t.vps.akses.judul}</h2>
      </div>
      <dl>
        <Baris label={t.vps.akses.vps} nilai={`${info?.pengguna ?? ''}@${info?.host ?? ''}:${info?.port ?? ''}`} mono />
        <Baris label={t.vps.akses.sidik} nilai={info?.sidik ?? '-'} mono />
        <Baris
          label={t.vps.akses.loginPassword}
          nilai={loginMati ? t.vps.akses.loginMati : t.vps.akses.loginNyala}
        />
      </dl>
      {!loginMati && (
        <Button size="sm" variant="primary" disabled={nonaktif} onClick={() => void amankan()}>
          {t.vps.akses.matikanLogin}
        </Button>
      )}

      <section className="space-y-2 pt-3 border-t border-slate-100 dark:border-slate-800/80">
        {teksEkspor === null ? (
          <Button size="sm" variant="secondary" disabled={nonaktif} onClick={() => void ekspor()}>
            {t.vps.akses.ekspor}
          </Button>
        ) : (
          <div className="space-y-2">
            <p className="text-xs text-slate-500 dark:text-slate-400 leading-relaxed">{t.vps.akses.eksporIsi}</p>
            <AreaTeks id="teks-ekspor" label={t.vps.akses.ekspor} nilai={teksEkspor} bacaSaja />
            <div className="flex gap-2">
              <Button size="sm" variant="secondary" onClick={() => void salin(teksEkspor)}>
                {tersalin ? (
                  <Check aria-hidden="true" className="w-3.5 h-3.5" />
                ) : (
                  <Copy aria-hidden="true" className="w-3.5 h-3.5" />
                )}
                <span>{tersalin ? t.vps.akses.tersalin : t.vps.akses.salin}</span>
              </Button>
              <Button size="sm" variant="ghost" onClick={tutupEkspor}>
                {t.vps.akses.tutup}
              </Button>
            </div>
          </div>
        )}
      </section>

      <section className="space-y-2 pt-3 border-t border-slate-100 dark:border-slate-800/80">
        {konfirmasi === 'cabut' && (
          <Konfirmasi
            id="judul-cabut"
            judul={t.vps.akses.cabutJudul}
            isi={t.vps.akses.cabutIsi}
            bahaya
            sibuk={nonaktif}
            onYa={() => {
              setKonfirmasi(null);
              void cabutAkses();
            }}
            onBatal={() => setKonfirmasi(null)}
          />
        )}
        {konfirmasi === 'hapus' && (
          <Konfirmasi
            id="judul-hapus"
            judul={t.vps.akses.hapusJudul}
            isi={t.vps.akses.hapusIsi}
            bahaya
            sibuk={nonaktif}
            onYa={() => {
              setKonfirmasi(null);
              void lupakan();
            }}
            onBatal={() => setKonfirmasi(null)}
          />
        )}
        {konfirmasi === null && (
          <div className="flex flex-wrap gap-2">
            <Button size="sm" variant="danger" disabled={nonaktif} onClick={() => setKonfirmasi('cabut')}>
              {t.vps.akses.cabut}
            </Button>
            <Button size="sm" variant="secondary" disabled={nonaktif} onClick={() => setKonfirmasi('hapus')}>
              {t.vps.akses.hapus}
            </Button>
          </div>
        )}
      </section>
    </Card>
  );
}
