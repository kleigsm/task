import { User } from './Models'
import { MOCK_USERS } from './MockData'
import { preferences } from '@kit.ArkData'

const PREF_NAME = 'vbdog_user'
const KEY_LAST = 'lastUser'

export class UserManager {
  private static instance: UserManager | null = null
  private dataPrefs: preferences.Preferences | null = null
  currentUser: User | null = null
  isLoggedIn: boolean = false

  onProfilePage: object | null = null
  onDetailPage: object | null = null
  onFeedPage: object | null = null

  // Cache Sets — synced with bridge API + persisted to DataStore
  followedIds: Set<string> = new Set()
  likedPostIds: Set<string> = new Set()
  collectedPostIds: Set<string> = new Set()

  static getInstance(): UserManager {
    if (!UserManager.instance) UserManager.instance = new UserManager()
    return UserManager.instance
  }

  async init(ctx: Context): Promise<void> {
    this.dataPrefs = await preferences.getPreferences(ctx, PREF_NAME)
    let uid = await this.dataPrefs.get(KEY_LAST, '') as string
    if (uid) {
      let u = MOCK_USERS.find((x: User) => x.id === uid)
      if (!u) { u = new User(); u.id = uid; u.username = 'user'; u.displayName = '用户'; u.bio = ''; u.followers = 0; u.following = 0; u.level = 1; MOCK_USERS.push(u) }
      this.currentUser = u; this.isLoggedIn = true
      // Restore cached data
      await this.loadCache()
    }
  }

  private async loadCache(): Promise<void> {
    if (!this.dataPrefs || !this.currentUser) return
    let uid = this.currentUser.id
    let sf = await this.dataPrefs.get(uid + '_f', '') as string
    if (sf) { try { this.followedIds = new Set(JSON.parse(sf) as string[]) } catch (e) {} }
    let sl = await this.dataPrefs.get(uid + '_l', '') as string
    if (sl) { try { this.likedPostIds = new Set(JSON.parse(sl) as string[]) } catch (e) {} }
    let sc = await this.dataPrefs.get(uid + '_c', '') as string
    if (sc) { try { this.collectedPostIds = new Set(JSON.parse(sc) as string[]) } catch (e) {} }
  }

  private async saveCache(): Promise<void> {
    if (!this.dataPrefs || !this.currentUser) return
    let uid = this.currentUser.id
    let fa: string[] = []; this.followedIds.forEach((id: string) => { fa.push(id) })
    await this.dataPrefs.put(uid + '_f', JSON.stringify(fa))
    let la: string[] = []; this.likedPostIds.forEach((id: string) => { la.push(id) })
    await this.dataPrefs.put(uid + '_l', JSON.stringify(la))
    let ca: string[] = []; this.collectedPostIds.forEach((id: string) => { ca.push(id) })
    await this.dataPrefs.put(uid + '_c', JSON.stringify(ca))
    await this.dataPrefs.flush()
  }

  async saveProfile(name: string, bio: string, avatar: string): Promise<void> {
    if (this.currentUser) { this.currentUser.displayName = name; this.currentUser.bio = bio; this.currentUser.avatar = avatar }
    if (this.dataPrefs && this.currentUser) {
      await this.dataPrefs.put(KEY_LAST, this.currentUser.id)
      await this.dataPrefs.flush()
    }
    this.notifyProfilePage()
  }

  async login(phone: string, nickname: string): Promise<void> {
    let uid = 'u' + phone.substring(0, 8)
    // Reset all caches
    this.followedIds = new Set(); this.likedPostIds = new Set(); this.collectedPostIds = new Set()
    let u = MOCK_USERS.find((x: User) => x.id === uid)
    if (!u) { u = new User(); u.id = uid; u.username = 'user_' + phone.substring(0, 6); u.displayName = nickname || '新用户'; u.bio = 'VBDog社区成员'; u.followers = 0; u.following = 0; u.level = 1; MOCK_USERS.push(u) }
    this.currentUser = u; this.isLoggedIn = true
    if (this.dataPrefs) { await this.dataPrefs.put(KEY_LAST, uid); await this.dataPrefs.flush() }
    await this.loadCache()
    this.notifyProfilePage()
  }

  async logout(): Promise<void> {
    if (this.currentUser && this.dataPrefs) await this.saveCache()
    this.currentUser = null; this.isLoggedIn = false
    this.followedIds = new Set(); this.likedPostIds = new Set(); this.collectedPostIds = new Set()
    if (this.dataPrefs) { await this.dataPrefs.put(KEY_LAST, ''); await this.dataPrefs.flush() }
  }

  getCurrentUser(): User { return this.currentUser || MOCK_USERS[0] }

  get followingCount(): number { return this.followedIds.size }
  get followerCount(): number { return this.currentUser?.followers || 0 }
  getLikeCount(_uid: string): number { return this.likedPostIds.size }
  addLike(_uid: string): void {}

  notifyProfilePage(): void {
    if (this.onProfilePage) {
      let pf = this.onProfilePage as Record<string, Function> | null
      if (pf && typeof pf['refresh'] === 'function') pf['refresh']()
    }
    if (this.onDetailPage) {
      let dp = this.onDetailPage as Record<string, Function> | null
      if (dp && typeof dp['onProfileChanged'] === 'function') dp['onProfileChanged']()
    }
  }

  notifyPages(): void { this.notifyProfilePage() }

  followUser(uid: string): void {
    this.followedIds.add(uid)
    let t = MOCK_USERS.find((u: User) => u.id === uid)
    if (t) t.followers++
    this.notifyProfilePage(); this.saveCache()
  }
  unfollowUser(uid: string): void {
    this.followedIds.delete(uid)
    let t = MOCK_USERS.find((u: User) => u.id === uid)
    if (t && t.followers > 0) t.followers--
    this.notifyProfilePage(); this.saveCache()
  }
  isUserFollowed(uid: string): boolean { return this.followedIds.has(uid) }

  async saveSets(): Promise<void> { await this.saveCache() }
}
