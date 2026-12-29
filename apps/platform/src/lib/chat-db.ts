import { promises as fs } from "fs";
import path from "path";

export type ChatStatus = "pending" | "accepted" | "declined" | "closed";

export type ChatMessage = {
  id: string;
  from: "patient" | "doctor";
  text: string;
  createdAt: string;
};

export type ChatThread = {
  id: string;
  patientId: string;
  patientName: string;
  physician: string;
  status: ChatStatus;
  /** Optional reason the patient gave when requesting the chat. */
  reason?: string;
  createdAt: string;
  updatedAt: string;
  messages: ChatMessage[];
};

type ChatDb = { threads: ChatThread[] };

const DATA_DIR = process.cwd().includes(`${path.sep}apps${path.sep}platform`)
  ? path.join(process.cwd(), "data")
  : path.join(process.cwd(), "apps", "platform", "data");
const CHAT_PATH = path.join(DATA_DIR, "chats.json");

const MAX_TEXT = 2000;

// Serialise read-modify-write cycles so concurrent requests can't clobber each other.
let queue: Promise<unknown> = Promise.resolve();
function locked<T>(fn: () => Promise<T>): Promise<T> {
  const run = queue.then(fn, fn);
  queue = run.catch(() => undefined);
  return run;
}

async function read(): Promise<ChatDb> {
  try {
    const parsed = JSON.parse(await fs.readFile(CHAT_PATH, "utf8")) as ChatDb;
    if (Array.isArray(parsed.threads)) return parsed;
  } catch {
    /* empty db below */
  }
  return { threads: [] };
}

async function write(db: ChatDb) {
  await fs.mkdir(DATA_DIR, { recursive: true });
  await fs.writeFile(CHAT_PATH, JSON.stringify(db, null, 2), "utf8");
}

function newId(prefix: string) {
  return `${prefix}-${Date.now().toString(36)}-${Math.random()
    .toString(36)
    .slice(2, 6)}`;
}

export class ChatError extends Error {
  constructor(
    message: string,
    public status = 400
  ) {
    super(message);
  }
}

export async function listThreads(filter: {
  patientId?: string;
  physician?: string;
}): Promise<ChatThread[]> {
  const db = await read();
  return db.threads
    .filter(
      (t) =>
        (!filter.patientId || t.patientId === filter.patientId) &&
        (!filter.physician ||
          t.physician.trim().toLowerCase() ===
            filter.physician.trim().toLowerCase())
    )
    .sort((a, b) => b.updatedAt.localeCompare(a.updatedAt));
}

export async function getThread(id: string): Promise<ChatThread | null> {
  const db = await read();
  return db.threads.find((t) => t.id === id) ?? null;
}

export function requestChat(input: {
  patientId?: string;
  patientName?: string;
  physician?: string;
  reason?: string;
}): Promise<ChatThread> {
  return locked(async () => {
    const patientId = input.patientId?.trim();
    const patientName = input.patientName?.trim();
    const physician = input.physician?.trim();
    if (!patientId || !patientName || !physician) {
      throw new ChatError("patientId, patientName and physician are required");
    }
    const db = await read();
    // One live conversation per patient: reuse a pending/accepted one.
    const live = db.threads.find(
      (t) =>
        t.patientId === patientId &&
        (t.status === "pending" || t.status === "accepted")
    );
    if (live) return live;

    const now = new Date().toISOString();
    const thread: ChatThread = {
      id: newId("chat"),
      patientId,
      patientName,
      physician,
      status: "pending",
      reason: input.reason?.trim().slice(0, 500) || undefined,
      createdAt: now,
      updatedAt: now,
      messages: [],
    };
    db.threads.unshift(thread);
    await write(db);
    return thread;
  });
}

/** Only the doctor decides: accept / decline a pending request, or close an open chat. */
export function decide(
  id: string,
  action: "accept" | "decline" | "close"
): Promise<ChatThread> {
  return locked(async () => {
    const db = await read();
    const thread = db.threads.find((t) => t.id === id);
    if (!thread) throw new ChatError("Chat not found", 404);

    if (action === "accept" || action === "decline") {
      if (thread.status !== "pending") {
        throw new ChatError("Only pending requests can be accepted or declined", 409);
      }
      thread.status = action === "accept" ? "accepted" : "declined";
    } else if (action === "close") {
      if (thread.status !== "accepted") {
        throw new ChatError("Only an open chat can be closed", 409);
      }
      thread.status = "closed";
    } else {
      throw new ChatError("Unknown action");
    }
    thread.updatedAt = new Date().toISOString();
    await write(db);
    return thread;
  });
}

export function postMessage(
  id: string,
  from: string,
  rawText: string
): Promise<ChatThread> {
  return locked(async () => {
    if (from !== "patient" && from !== "doctor") {
      throw new ChatError("from must be 'patient' or 'doctor'");
    }
    const text = (rawText ?? "").trim();
    if (!text) throw new ChatError("Message is empty");
    if (text.length > MAX_TEXT) throw new ChatError("Message is too long");

    const db = await read();
    const thread = db.threads.find((t) => t.id === id);
    if (!thread) throw new ChatError("Chat not found", 404);
    if (thread.status !== "accepted") {
      throw new ChatError("Chat has not been accepted by the doctor", 403);
    }
    const now = new Date().toISOString();
    thread.messages.push({ id: newId("m"), from, text, createdAt: now });
    thread.updatedAt = now;
    await write(db);
    return thread;
  });
}
