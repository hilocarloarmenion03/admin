import Link from "next/link";
import { requireRole } from "@/lib/auth/authorization";
import { createClient } from "@/lib/supabase/server";
import styles from "./catalog.module.css";

type DemoTitle = {
  title_key: string;
  title: string;
  manga_chapters: number;
  manga_sample_id: string;
  anime_seasons: number;
  anime_episodes: number;
  merch_title: string;
  verified_at: string;
};

const verifiedDate = new Intl.DateTimeFormat("en-PH", { dateStyle: "medium", timeZone: "Asia/Manila" });

export default async function DemoCatalog() {
  await requireRole("executive");
  const db = await createClient();
  const { data, error } = await db.rpc("hq_demo_catalog_links");
  const titles: DemoTitle[] | null = !error && Array.isArray(data) ? data : null;

  return <main>
    <header>
      <h1>Classroom catalog</h1>
      <p>Follow each original story from MangaLight to its Anime preview and Merch concept.</p>
    </header>
    {!titles ? <p role="alert">The classroom catalog could not load.</p>
      : titles.length === 0 ? <p>No classroom catalog links are available yet.</p>
      : <ul className={styles.catalog}>
        {titles.map(title => {
          const query = new URLSearchParams({ q: title.title }).toString();
          const mangaQuery = new URLSearchParams({ view: "samples", sample: title.manga_sample_id, q: title.title }).toString();
          return <li key={title.title_key}>
            <h2>{title.title}</h2>
            <p><Link href={`https://mangalightnovel-da1l.vercel.app/portal?${mangaQuery}`}>MangaLight</Link> · {title.manga_chapters} sample chapters</p>
            <p><Link href={`https://anime-rust-zeta.vercel.app/shows?${query}`}>Anime</Link> · {title.anime_seasons} {title.anime_seasons === 1 ? "season" : "seasons"}, {title.anime_episodes} preview episodes</p>
            <p><Link href={`https://merch-three-fawn.vercel.app/portal/samples?${query}`}>Merch</Link> · {title.merch_title.replace(/^\[QA\] [^·]+ · /, "")}</p>
            <p>Source records checked {verifiedDate.format(new Date(title.verified_at))}</p>
          </li>;
        })}
      </ul>}
  </main>;
}
