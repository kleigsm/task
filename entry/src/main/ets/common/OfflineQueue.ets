import { preferences } from '@kit.ArkData'
import { api } from './ApiClient'

interface QueuedOp {
  type: string
  payload: Record<string, Object>
  time: number
}

export class OfflineQueue {
  private static inst: OfflineQueue | null = null
  private queue: QueuedOp[] = []
  private prefs: preferences.Preferences | null = null
  private flushing: boolean = false

  static getInstance(): OfflineQueue {
    if (!OfflineQueue.inst) OfflineQueue.inst = new OfflineQueue()
    return OfflineQueue.inst
  }

  async init(ctx: Context): Promise<void> {
    this.prefs = await preferences.getPreferences(ctx, 'vbdog_queue')
    let raw = await this.prefs.get('ops', '') as string
    if (raw) {
      try { this.queue = JSON.parse(raw) as QueuedOp[] } catch (_e) { this.queue = [] }
    }
  }

  /** Add operation — always tries to send, queues if offline */
  enqueue(type: string, payload: Record<string, Object>): void {
    if (api.isConnected()) {
      // Online — send immediately
      this.sendOp(type, payload)
    } else {
      // Offline — queue for later
      this.queue.push({ type: type, payload: payload, time: Date.now() })
      this.save()
    }
  }

  /** Flush all queued operations */
  async flush(): Promise<void> {
    if (this.flushing || this.queue.length === 0) return
    this.flushing = true
    let ops = [...this.queue]
    this.queue = []
    this.save()
    for (let op of ops) {
      this.sendOp(op.type, op.payload)
      // Small delay between operations to avoid overwhelming the connection
      await this.delay(100)
    }
    this.flushing = false
  }

  getQueuedCount(): number {
    return this.queue.length
  }

  private sendOp(type: string, payload: Record<string, Object>): void {
    api.send(type, payload)
  }

  private async save(): Promise<void> {
    if (this.prefs) {
      await this.prefs.put('ops', JSON.stringify(this.queue))
      await this.prefs.flush()
    }
  }

  private delay(ms: number): Promise<void> {
    return new Promise<void>((resolve: Function) => { setTimeout(() => { resolve() }, ms) })
  }
}
