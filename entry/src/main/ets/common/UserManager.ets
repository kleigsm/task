import { User } from './Models'
import { MOCK_USERS } from './MockData'
import { preferences } from '@kit.ArkData'

const PREF_NAME = 'vbdog_user'
const KEY_USER_ID = 'loggedInUserId'
const KEY_PHONE = 'loggedInPhone'

export class UserManager {
  private static instance: UserManager | null = null
  private dataPrefs: preferences.Preferences | null = null
  currentUser: User | null = null
  isLoggedIn: boolean = false

  static getInstance(): UserManager {
    if (!UserManager.instance) UserManager.instance = new UserManager()
    return UserManager.instance
  }

  async init(ctx: Context): Promise<void> {
    this.dataPrefs = await preferences.getPreferences(ctx, PREF_NAME)
    let uid = await this.dataPrefs.get(KEY_USER_ID, '') as string
    let phone = await this.dataPrefs.get(KEY_PHONE, '') as string
    if (uid) {
      let u = MOCK_USERS.find((x: User) => x.id === uid)
      if (!u && phone) {
        // User registered last session but MOCK_USERS reset on restart
        u = new User()
        u.id = uid; u.username = 'user_' + phone.substring(0, 6); u.displayName = '用户' + phone.substring(0, 4)
        u.bio = 'VBDog社区成员'; u.followers = 0; u.following = 0; u.postCount = 0; u.level = 1
        MOCK_USERS.push(u)
      }
      if (u) { this.currentUser = u; this.isLoggedIn = true }
      else { this.isLoggedIn = false; this.currentUser = null }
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
      user.followers = 0; user.following = 0; user.postCount = 0; user.level = 1; user.likesReceived = 0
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

  getCurrentUser(): User {
    return this.currentUser || MOCK_USERS[0]
  }

  followUser(uid: string): void { this.followedIds.add(uid) }
  unfollowUser(uid: string): void { this.followedIds.delete(uid) }
  isUserFollowed(uid: string): boolean { return this.followedIds.has(uid) }
}
