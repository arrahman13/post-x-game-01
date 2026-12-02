// main.ts — entrypoint for "The agent builds a game from one prompt"
// (post-x-the-agent-builds-a-game-from-20261202-0800).
//
// The entry's job is small and exact: take POST.json from the repository
// root — the address of the X post that carries the video — and copy it into
// the grader's output directory, so the house can read the post and its
// counts. Nothing else is written, and nothing is fetched: the game itself
// lives in game/ and the video in video/ for people to watch.
//
// The output directory comes from MAKEFUN_OUTPUT_DIR, or from the first
// command-line argument, or defaults to ./out beside this file. The grader
// runs with a read-only working directory, so we never write to the cwd.
import { copyFileSync, existsSync, mkdirSync, readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const outDir =
  process.env.MAKEFUN_OUTPUT_DIR || process.argv[2] || join(here, "out");
const postPath = join(here, "POST.json");

if (!existsSync(postPath)) {
  console.error("POST.json is missing from the repository root");
  process.exit(1);
}

const post = JSON.parse(readFileSync(postPath, "utf8"));
const looksLikeXPost =
  post &&
  typeof post.url === "string" &&
  /^https?:\/\/(www\.|mobile\.)?(x\.com|twitter\.com)\//.test(post.url);

if (!looksLikeXPost) {
  console.error("POST.json does not hold a valid X post URL");
  process.exit(1);
}

mkdirSync(outDir, { recursive: true });
const dest = join(outDir, "POST.json");
copyFileSync(postPath, dest);

// Verify the copy landed intact: the house reads this exact file, so a
// truncated or partial write must fail loudly here instead of silently
// shipping a broken entry.
const copied = readFileSync(dest, "utf8");
if (copied !== readFileSync(postPath, "utf8")) {
  console.error("POST.json copy verification failed: bytes differ");
  process.exit(1);
}
console.log("POST.json copied to", dest);
console.log("post:", post.url);
