import { readFileSync } from "node:fs";
import { gunzipSync } from "node:zlib";
import { decodificar } from "../web/js/core.js";

export const meta = JSON.parse(readFileSync("web/dados/meta.json"));
const bytes = gunzipSync(readFileSync("web/dados/respostas.bin.gz"));
export const base = decodificar(meta, bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.length));
