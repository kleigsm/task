import { User } from './Models'
import { MOCK_USERS } from './MockData'
import { preferences } from '@kit.ArkData'

const PREF_NAME = 'vbdog_user'
const KEY_USER_ID = 'loggedInUserId'
const KEY_PHONE = 'loggedInPhone'
const KEY_DISPLAY_NAME = 'displayName'
const KEY_BIO = 'bio'
const KEY_AVATAR = 'avatar'
const KEY_FOLLOWED = 'followedIds'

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

  async init(ctx: Context): Promise<void> {
    this.dataPrefs = await preferences.getPreferences(ctx, PREF_NAME)
    let uid = await this.dataPrefs.get(KEY_USER_ID, '') as string
    let phone = await this.dataPrefs.get(KEY_PHONE, '') as string
    let savedName = await this.dataPrefs.get(KEY_DISPLAY_NAME, '') as string
    let savedBio = await this.dataPrefs.get(KEY_BIO, '') as string
    let savedAvatar = await this.dataPrefs.get(KEY_AVATAR, '') as string
    let savedFollowed = await this.dataPrefs.get(KEY_FOLLOWED, '') as string
    if (savedFollowed) {
      try { this.followedIds = new Set(JSON.parse(savedFollowed) as string[]) } catch (e) {}
    }
    let savedLikes = await this.dataPrefs.get('likedPostIds', '') as string
    if (savedLikes) {
      try { this.likedPostIds = new Set(JSON.parse(savedLikes) as string[]) } catch (e) {}
    }
    let savedCollects = await this.dataPrefs.get('collectedPostIds', '') as string
    if (savedCollects) {
      try { this.collectedPostIds = new Set(JSON.parse(savedCollects) as string[]) } catch (e) {}
    }
    // Seed demo data: pre-like & pre-collect for new users
    if (this.likedPostIds.size === 0) { this.likedPostIds.add('p1'); this.likedPostIds.add('p3') }
    if (this.collectedPostIds.size === 0) { this.collectedPostIds.add('p2'); this.collectedPostIds.add('p4') }
    if (uid) {
      let u = MOCK_USERS.find((x: User) => x.id === uid)
      if (!u && phone) {
        u = new User()
        u.id = uid; u.username = 'user_' + phone.substring(0, 6)
        u.displayName = savedName || '用户' + phone.substring(0, 4)
        u.bio = savedBio || 'VBDog社区成员'
        u.avatar = savedAvatar || ''
        u.followers = 0; u.following = 0; u.postCount = 0; u.level = 1
        MOCK_USERS.push(u)
      }
      if (u) {
        // Restore saved profile over mock data
        if (savedName) u.displayName = savedName
        if (savedBio) u.bio = savedBio
        if (savedAvatar) u.avatar = savedAvatar
        this.currentUser = u; this.isLoggedIn = true
      } else { this.isLoggedIn = false; this.currentUser = null }
    }
  }

  async saveProfile(name: string, bio: string, avatar: string): Promise<void> {
    if (this.currentUser) {
      this.currentUser.displayName = name; this.currentUser.bio = bio; this.currentUser.avatar = avatar
    }
    if (this.dataPrefs) {
      await this.dataPrefs.put(KEY_DISPLAY_NAME, name)
      await this.dataPrefs.put(KEY_BIO, bio)
      await this.dataPrefs.put(KEY_AVATAR, avatar)
      await this.dataPrefs.flush()
    }
    if (this.onProfilePage && typeof (this.onProfilePage as Record<string, Function>)['refresh'] === 'function') {
      (this.onProfilePage as Record<string, Function>)['refresh']()
    }
  }

  async login(phone: string, nickname: string): Promise<void> {
    // Find existing user by "phone" or create new one
    let user = MOCK_USERS.find((u: User) => u.username.includes(phone.substring(0, 4)))
    if (!user) {
      // Create new user (add to mock array)
      user = new User()
      user.id = 'u' + phone.substring(0, 8)
      user.username = 'user_' + phone.substring(0, 6)
      user.displayName = nickname || '新用户'
      user.bio = 'VBDog社区成员'
      user.followers = 568; user.following = 12; user.postCount = 0; user.level = 1; user.likesReceived = 234
      MOCK_USERS.push(user)
    }
    this.currentUser = user
    this.isLoggedIn = true
    if (this.dataPrefs) {
      await this.dataPrefs.put(KEY_USER_ID, user.id)
      await this.dataPrefs.put(KEY_PHONE, phone)
      await this.dataPrefs.flush()
    }
  }

  async logout(): Promise<void> {
    this.currentUser = null
    this.isLoggedIn = false
    if (this.dataPrefs) {
      await this.dataPrefs.put(KEY_USER_ID, '')
      await this.dataPrefs.flush()
    }
  }

  private followedIds: Set<string> = new Set()
  private followerIds: Set<string> = new Set()
  private userLikes: Map<string, number> = new Map()
  likedPostIds: Set<string> = new Set()
  collectedPostIds: Set<string> = new Set()

  get followingCount(): number {
    let base = this.currentUser?.following || 0
    return this.followedIds.size + base
  }
  get followerCount(): number {
    // Followers = base from MOCK_USER data (updated dynamically by followUser/unfollowUser)
    let u = this.currentUser || MOCK_USERS[0]
    return u.followers
  }

  private bumpProfile(): void {
    AppStorage.setOrCreate('profileVersion', (AppStorage.get('profileVersion') as number || 0) + 1)
  }

  addLike(uid: string): void {
    this.userLikes.set(uid, (this.userLikes.get(uid) || 0) + 1)
    this.bumpProfile()
  }
  getLikeCount(uid: string): number {
    return (this.userLikes.get(uid) || 0) + (MOCK_USERS.find((u: User) => u.id === uid)?.likesReceived || 0)
  }

  getCurrentUser(): User {
    return this.currentUser || MOCK_USERS[0]
  }

  notifyPages(): void {
    let pf = this.onProfilePage as Record<string, Function> | null
    let dp = this.onDetailPage as Record<string, Function> | null
    if (pf && typeof pf['refresh'] === 'function') pf['refresh']()
    if (dp && typeof dp['onProfileChanged'] === 'function') dp['onProfileChanged']()
  }

  async saveSets(): Promise<void> {
    if (this.dataPrefs) {
      let fa: string[] = []; this.followedIds.forEach((id: string) => { fa.push(id) })
      await this.dataPrefs.put(KEY_FOLLOWED, JSON.stringify(fa))
      let la: string[] = []; this.likedPostIds.forEach((id: string) => { la.push(id) })
      await this.dataPrefs.put('likedPostIds', JSON.stringify(la))
      let ca: string[] = []; this.collectedPostIds.forEach((id: string) => { ca.push(id) })
      await this.dataPrefs.put('collectedPostIds', JSON.stringify(ca))
      await this.dataPrefs.flush()
    }
  }
  followUser(uid: string): void {
    this.followedIds.add(uid)
    // Also increment the followed user's follower count in MOCK_USER data
    let target = MOCK_USERS.find((u: User) => u.id === uid)
    if (target) target.followers++
    this.notifyPages(); this.saveSets()
  }
  unfollowUser(uid: string): void {
    this.followedIds.delete(uid)
    let target = MOCK_USERS.find((u: User) => u.id === uid)
    if (target && target.followers > 0) target.followers--
    this.notifyPages(); this.saveSets()
  }
  isUserFollowed(uid: string): boolean { return this.followedIds.has(uid) }
}
