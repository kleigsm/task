import { User } from './Models'
import { MOCK_USERS } from './MockData'
import { preferences } from '@kit.ArkData'

const PREF_NAME = 'vbdog_user'
const KEY_LAST_USER = 'lastUserId'

export class UserManager {
  private static instance: UserManager | null = null
  private dataPrefs: preferences.Preferences | null = null
  currentUser: User | null = null
  isLoggedIn: boolean = false

  onProfilePage: object | null = null
  onDetailPage: object | null = null
  onFeedPage: object | null = null

  static getInstance(): UserManager {
    if (!UserManager.instance) UserManager.instance = new UserManager()
    return UserManager.instance
  }

  private k(uid: string, key: string): string { return uid + '_' + key }

  async init(ctx: Context): Promise<void> {
    this.dataPrefs = await preferences.getPreferences(ctx, PREF_NAME)
    let uid = await this.dataPrefs.get(KEY_LAST_USER, '') as string
    if (uid) await this.loadUserData(uid)
  }

  private async loadUserData(uid: string): Promise<void> {
    let savedName = await this.dataPrefs!.get(this.k(uid, 'name'), '') as string
    let savedBio = await this.dataPrefs!.get(this.k(uid, 'bio'), '') as string
    let savedAv = await this.dataPrefs!.get(this.k(uid, 'av'), '') as string
    let phone = await this.dataPrefs!.get(this.k(uid, 'phone'), '') as string
    let sf = await this.dataPrefs!.get(this.k(uid, 'f'), '') as string
    if (sf) { try { this.followedIds = new Set(JSON.parse(sf) as string[]) } catch (e) {} }
    let sl = await this.dataPrefs!.get(this.k(uid, 'l'), '') as string
    if (sl) { try { this.likedPostIds = new Set(JSON.parse(sl) as string[]) } catch (e) {} }
    let sc = await this.dataPrefs!.get(this.k(uid, 'c'), '') as string
    if (sc) { try { this.collectedPostIds = new Set(JSON.parse(sc) as string[]) } catch (e) {} }

    let u = MOCK_USERS.find((x: User) => x.id === uid)
    if (!u && phone) {
      u = new User(); u.id = uid; u.username = 'user_' + phone.substring(0, 6)
      u.displayName = savedName || '用户' + phone.substring(0, 4)
      u.bio = savedBio || 'VBDog社区成员'; u.avatar = savedAv || ''
      u.followers = 0; u.following = 0; u.postCount = 0; u.level = 1; u.likesReceived = 0
      MOCK_USERS.push(u)
    }
    if (u) {
      if (savedName) u.displayName = savedName
      if (savedBio) u.bio = savedBio
      if (savedAv) u.avatar = savedAv
      this.currentUser = u; this.isLoggedIn = true
    }
  }

  private async saveUserData(): Promise<void> {
    if (!this.dataPrefs || !this.currentUser) return
    let uid = this.currentUser.id; let u = this.currentUser
    await this.dataPrefs.put(this.k(uid, 'name'), u.displayName)
    await this.dataPrefs.put(this.k(uid, 'bio'), u.bio)
    await this.dataPrefs.put(this.k(uid, 'av'), u.avatar || '')
    let fa: string[] = []; this.followedIds.forEach((id: string) => { fa.push(id) })
    await this.dataPrefs.put(this.k(uid, 'f'), JSON.stringify(fa))
    let la: string[] = []; this.likedPostIds.forEach((id: string) => { la.push(id) })
    await this.dataPrefs.put(this.k(uid, 'l'), JSON.stringify(la))
    let ca: string[] = []; this.collectedPostIds.forEach((id: string) => { ca.push(id) })
    await this.dataPrefs.put(this.k(uid, 'c'), JSON.stringify(ca))
    await this.dataPrefs.put(KEY_LAST_USER, uid)
    await this.dataPrefs.flush()
  }

  async saveProfile(name: string, bio: string, avatar: string): Promise<void> {
    if (this.currentUser) { this.currentUser.displayName = name; this.currentUser.bio = bio; this.currentUser.avatar = avatar }
    await this.saveUserData()
    let pf = this.onProfilePage as Record<string, Function> | null
    if (pf && typeof pf['refresh'] === 'function') pf['refresh']()
  }

  async login(phone: string, nickname: string): Promise<void> {
    let uid = 'u' + phone.substring(0, 8)
    // Save previous user data first
    if (this.currentUser && this.currentUser.id !== uid) await this.saveUserData()
    // Reset sets for new user
    this.followedIds = new Set(); this.likedPostIds = new Set(); this.collectedPostIds = new Set()
    // Load or create user
    await this.loadUserData(uid)
    if (!this.currentUser || this.currentUser.id !== uid) {
      let u = MOCK_USERS.find((x: User) => x.id === uid)
      if (!u) { u = new User(); u.id = uid; u.username = 'user_' + phone.substring(0, 6); u.displayName = nickname || '新用户'; u.bio = 'VBDog社区成员'; u.followers = 0; u.following = 0; u.postCount = 0; u.level = 1; MOCK_USERS.push(u) }
      this.currentUser = u; this.isLoggedIn = true
      if (this.dataPrefs) { await this.dataPrefs.put(this.k(uid, 'phone'), phone); await this.dataPrefs.put(KEY_LAST_USER, uid); await this.dataPrefs.flush() }
    }
    this.notifyPages()
  }

  async logout(): Promise<void> {
    if (this.currentUser) await this.saveUserData()
    this.currentUser = null; this.isLoggedIn = false
    this.followedIds = new Set(); this.likedPostIds = new Set(); this.collectedPostIds = new Set()
    if (this.dataPrefs) { await this.dataPrefs.put(KEY_LAST_USER, ''); await this.dataPrefs.flush() }
  }

  async saveSets(): Promise<void> { await this.saveUserData() }

  private followedIds: Set<string> = new Set()
  likedPostIds: Set<string> = new Set()
  collectedPostIds: Set<string> = new Set()

  get followingCount(): number { return this.followedIds.size }
  get followerCount(): number { return this.currentUser?.followers || 0 }
  addLike(_uid: string): void {} // no-op for simplicity
  getLikeCount(_uid: string): number { return 0 }

  getCurrentUser(): User { return this.currentUser || MOCK_USERS[0] }

  notifyPages(): void {
    let pf = this.onProfilePage as Record<string, Function> | null
    let dp = this.onDetailPage as Record<string, Function> | null
    if (pf && typeof pf['refresh'] === 'function') pf['refresh']()
    if (dp && typeof dp['onProfileChanged'] === 'function') dp['onProfileChanged']()
  }

  followUser(uid: string): void {
    this.followedIds.add(uid)
    let t = MOCK_USERS.find((u: User) => u.id === uid)
    if (t) t.followers++
    this.notifyPages(); this.saveSets()
  }
  unfollowUser(uid: string): void {
    this.followedIds.delete(uid)
    let t = MOCK_USERS.find((u: User) => u.id === uid)
    if (t && t.followers > 0) t.followers--
    this.notifyPages(); this.saveSets()
  }
  isUserFollowed(uid: string): boolean { return this.followedIds.has(uid) }
}
