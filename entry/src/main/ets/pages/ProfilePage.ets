import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_BORDER,
  S_XS, S_SM, S_MD, S_LG, S_XL, S_2XL, R_LG, F_CAPT, F_SM, F_BODY, F_LG, F_H3 } from '../common/Constants'
import { Post, User } from '../common/Models'
import { MOCK_POSTS, MOCK_USERS } from '../common/MockData'
import { UserManager } from '../common/UserManager'
import router from '@ohos.router'

@Component export struct ProfilePage {
  @State tab: number = 0
  @State displayName: string = ''
  @State bio: string = ''
  @State avatar: string = ''
  @State level: number = 1
  @State username: string = ''
  @State followers: number = 0
  @State following: number = 0
  @State likesReceived: number = 0
  @State postCount: number = 0
  private userMgr: UserManager = UserManager.getInstance()
  private myPosts: Post[] = MOCK_POSTS.filter((p: Post) => p.isLiked)
  private collected: Post[] = MOCK_POSTS.filter((p: Post) => p.isCollected)

  aboutToAppear(): void { this.refreshUser() }
  onPageShow(): void { this.refreshUser() }
  refreshUser(): void {
    let u = this.userMgr.getCurrentUser()
    this.displayName = u.displayName; this.bio = u.bio; this.avatar = u.avatar || '🐕'
    this.level = u.level; this.username = u.username
    this.followers = u.followers; this.following = u.following
    this.likesReceived = u.likesReceived; this.postCount = u.postCount
  }

  build() {
    Column() {
      Column() {
        Row() {
          Text(this.avatar).fontSize(48).margin({ right: S_LG })
          Column() {
            Text(this.displayName).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold)
            Text('@' + this.username).fontSize(F_SM).fontColor(C_TEXT3).margin({ top: 2 })
            Text('Lv.' + this.level).fontSize(F_CAPT).fontColor(C_PRIMARY).fontWeight(FontWeight.Bold)
              .padding({ left: S_SM, right: S_SM, top: 2, bottom: 2 }).backgroundColor('#FFF3E0').borderRadius(8).margin({ top: 4 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Text('编辑').fontSize(F_SM).fontColor(C_PRIMARY).padding({ left: S_LG, right: S_LG, top: S_SM, bottom: S_SM })
            .borderRadius(16).borderWidth(1).borderColor(C_PRIMARY)
            .onClick(() => { router.pushUrl({ url: 'pages/EditProfilePage' }) })
        }.width('100%')
        Text(this.bio).fontSize(F_BODY).fontColor(C_TEXT2).margin({ top: S_MD }).width('100%')
        Row() {
          Column() { Text(this.followers.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('粉丝').fontSize(F_CAPT).fontColor(C_TEXT3) }
            .onClick(() => { this.tab = 2 }) // Switch to following tab
          Column() { Text(this.following.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('关注').fontSize(F_CAPT).fontColor(C_TEXT3) }.margin({ left: S_2XL })
            .onClick(() => { this.tab = 2 }) // Switch to following tab
          Column() { Text(this.likesReceived.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('获赞').fontSize(F_CAPT).fontColor(C_TEXT3) }.margin({ left: S_2XL })
        }.width('100%').margin({ top: S_MD })
      }.width('100%').padding(S_LG).backgroundColor(C_CARD)

      Row() {
        ForEach(['我的发布', '我的收藏', '我关注的'], (t: string, i: number) => {
          Text(t).fontSize(F_BODY).fontColor(this.tab === i ? C_PRIMARY : C_TEXT2)
            .fontWeight(this.tab === i ? FontWeight.Bold : FontWeight.Normal)
            .layoutWeight(1).textAlign(TextAlign.Center).padding({ top: S_MD, bottom: S_MD })
            .borderWidth({ bottom: this.tab === i ? 2 : 0 }).borderColor(this.tab === i ? C_PRIMARY : Color.Transparent)
            .onClick(() => { this.tab = i })
        }, (t: string, i: number) => i.toString())
      }.width('100%').backgroundColor(C_CARD)

      if (this.tab === 0) {
        List() {
          ForEach(this.myPosts, (p: Post) => {
            ListItem() {
              Row() {
                Column() {
                  Text(p.title).fontSize(F_BODY).fontColor(C_TEXT1).maxLines(1).width('100%')
                  Text(p.likes + '赞 · ' + p.collects + '收藏').fontSize(F_CAPT).fontColor(C_TEXT3).margin({ top: 2 })
                }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                Text('❤️').fontSize(20)
              }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
              .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: p.id } }) })
            }
          }, (p: Post) => p.id)
        }.layoutWeight(1).width('100%')
      } else if (this.tab === 1) {
        List() {
          ForEach(this.collected, (p: Post) => {
            ListItem() {
              Row() {
                Text('⭐').fontSize(16).margin({ right: S_MD })
                Text(p.title).fontSize(F_BODY).fontColor(C_TEXT1).layoutWeight(1).maxLines(1)
                Text(p.user.displayName).fontSize(F_CAPT).fontColor(C_TEXT3)
              }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
              .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: p.id } }) })
            }
          }, (p: Post) => p.id)
        }.layoutWeight(1).width('100%')
      } else {
        List() {
          ForEach(MOCK_USERS.filter((u: User) => u.id !== this.userMgr.getCurrentUser().id), (u: User) => {
            ListItem() {
              Row() {
                Text(u.avatar || '👤').fontSize(28).margin({ right: S_MD })
                Column() {
                  Text(u.displayName).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
                  Text('@' + u.username + ' · Lv.' + u.level).fontSize(F_CAPT).fontColor(C_TEXT3)
                }.layoutWeight(1).alignItems(HorizontalAlign.Start)
              }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
              .onClick(() => { router.pushUrl({ url: 'pages/UserPage', params: { userId: u.id } }) })
            }
          }, (u: User) => u.id)
        }.layoutWeight(1).width('100%')
      }

      Row() {
        Text('设置').fontSize(F_SM).fontColor(C_TEXT2).onClick(() => { router.pushUrl({ url: 'pages/SettingsPage' }) })
        Text('收藏').fontSize(F_SM).fontColor(C_TEXT2).margin({ left: S_2XL }).onClick(() => { router.pushUrl({ url: 'pages/CollectionPage' }) })
      }.width('100%').padding({ left: S_LG, top: S_MD, bottom: S_MD }).backgroundColor(C_CARD)
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
