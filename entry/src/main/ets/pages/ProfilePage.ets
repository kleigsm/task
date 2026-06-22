import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY,
  S_SM, S_MD, S_LG, S_XL, S_2XL, R_LG, F_CAPT, F_SM, F_BODY, F_LG } from '../common/Constants'
import { Post, User } from '../common/Models'
import { MOCK_POSTS, MOCK_USERS } from '../common/MockData'
import { UserManager } from '../common/UserManager'
import router from '@ohos.router'
import { promptAction } from '@kit.ArkUI'

@Component export struct ProfilePage {
  @State tab: number = 0
  @State nick: string = ''; @State bio: string = ''; @State av: string = '🐕'
  @State uname: string = ''; @State lv: number = 1
  @State fol: number = 0; @State fow: number = 0; @State lks: number = 0
  @State showFollowList: boolean = false; @State showFollowerList: boolean = false
  @State myPostList: Post[] = []
  @State likedList: Post[] = []
  @State collectedList: Post[] = []
  private um: UserManager = UserManager.getInstance()

  aboutToAppear(): void { this.um.onProfilePage = this; this.refresh() }

  refresh(): void {
    let u = this.um.getCurrentUser()
    this.nick = u.displayName; this.bio = u.bio; this.av = u.avatar || '🐕'
    this.uname = u.username; this.lv = u.level
    this.fol = this.um.followerCount; this.fow = this.um.followingCount
    this.lks = this.um.getLikeCount(u.id)
    let uid = u.id
    this.myPostList = MOCK_POSTS.filter((p: Post) => p.user.id === uid)
    this.likedList = MOCK_POSTS.filter((p: Post) => this.um.likedPostIds.has(p.id))
    this.collectedList = MOCK_POSTS.filter((p: Post) => this.um.collectedPostIds.has(p.id))
  }

  build() {
    // Always refresh data from UserManager on render
    let uid = this.um.getCurrentUser().id
    this.myPostList = MOCK_POSTS.filter((p: Post) => p.user.id === uid)
    this.likedList = MOCK_POSTS.filter((p: Post) => this.um.likedPostIds.has(p.id))
    this.collectedList = MOCK_POSTS.filter((p: Post) => this.um.collectedPostIds.has(p.id))

    Column() {
      Column() {
        Row() {
          Text(this.av).fontSize(48)
          Column() {
            Text(this.nick).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold)
            Text('@' + this.uname).fontSize(F_SM).fontColor(C_TEXT3).margin({ top: 2 })
            Text('Lv.' + this.lv).fontSize(F_CAPT).fontColor(C_PRIMARY).fontWeight(FontWeight.Bold)
              .padding({ left: S_SM, right: S_SM, top: 2, bottom: 2 }).backgroundColor('#FFF3E0').borderRadius(8).margin({ top: 4 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: S_LG })
          Text('编辑').fontSize(F_SM).fontColor(C_PRIMARY).padding({ left: S_LG, right: S_LG, top: S_SM, bottom: S_SM })
            .borderRadius(16).borderWidth(1).borderColor(C_PRIMARY)
            .onClick(() => { router.pushUrl({ url: 'pages/EditProfilePage' }) })
        }.width('100%')
        Text(this.bio).fontSize(F_BODY).fontColor(C_TEXT2).margin({ top: S_MD }).width('100%')
        Row() {
          Column() { Text(this.fol.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('粉丝').fontSize(F_CAPT).fontColor(C_TEXT3) }
            .onClick(() => { this.showFollowerList = !this.showFollowerList; this.showFollowList = false })
          Column() { Text(this.fow.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('关注').fontSize(F_CAPT).fontColor(C_TEXT3) }.margin({ left: S_2XL })
            .onClick(() => { this.showFollowList = !this.showFollowList; this.showFollowerList = false })
          Column() { Text(this.lks.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('获赞').fontSize(F_CAPT).fontColor(C_TEXT3) }.margin({ left: S_2XL })
        }.width('100%').margin({ top: S_MD })

        if (this.showFollowList) {
          Column() {
            Text('关注的人').fontSize(F_SM).fontColor(C_TEXT3).margin({ bottom: S_SM }).width('100%')
            ForEach(MOCK_USERS.filter((u2: User) => this.um.isUserFollowed(u2.id)), (u2: User) => {
              Row() {
                Text(u2.avatar || '👤').fontSize(22).margin({ right: S_SM })
                Column() { Text(u2.displayName).fontSize(F_BODY).fontColor(C_TEXT1); Text('Lv.' + u2.level).fontSize(F_CAPT).fontColor(C_TEXT3) }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                Button('取关').fontSize(12).fontColor('#FFFFFF').backgroundColor('#FF4757').borderRadius(14).height(30).padding({ left: S_MD, right: S_MD })
                  .onClick(() => { this.um.unfollowUser(u2.id); this.refresh(); promptAction.showToast({ message: '已取关', duration: 1000 }) })
              }.width('100%').padding({ top: S_SM, bottom: S_SM })
            }, (u2: User) => u2.id)
          }.width('100%').margin({ top: S_MD }).padding(S_MD).backgroundColor(C_BG).borderRadius(R_LG)
        }
        if (this.showFollowerList && this.fol > 0) {
          Column() {
            Text('粉丝').fontSize(F_SM).fontColor(C_TEXT3).margin({ bottom: S_SM }).width('100%')
            ForEach(MOCK_USERS.filter((u2: User) => this.um.isUserFollowed(u2.id)), (u2: User) => {
              Row() { Text(u2.avatar || '👤').fontSize(22).margin({ right: S_SM }); Text(u2.displayName).fontSize(F_BODY).fontColor(C_TEXT1).layoutWeight(1); Image($r('sys.symbol.chevron_right')).width(14).height(14).fillColor(C_TEXT3) }.width('100%').padding({ top: S_SM, bottom: S_SM })
            }, (u2: User) => u2.id)
          }.width('100%').margin({ top: S_MD }).padding(S_MD).backgroundColor(C_BG).borderRadius(R_LG)
        } else if (this.showFollowerList) {
          Column() {
            Text('暂无粉丝').fontSize(F_BODY).fontColor(C_TEXT3).padding(S_XL).width('100%').textAlign(TextAlign.Center)
          }.width('100%').margin({ top: S_MD }).padding(S_MD).backgroundColor(C_BG).borderRadius(R_LG)
        }
      }.width('100%').padding(S_LG).backgroundColor(C_CARD)

      Row() {
        ForEach(['我的发布', '我的喜欢', '我的收藏'], (t: string, i: number) => {
          Text(t).fontSize(F_BODY).fontColor(this.tab === i ? C_PRIMARY : C_TEXT2)
            .fontWeight(this.tab === i ? FontWeight.Bold : FontWeight.Normal)
            .layoutWeight(1).textAlign(TextAlign.Center).padding({ top: S_MD, bottom: S_MD })
            .borderWidth({ bottom: this.tab === i ? 2 : 0 }).borderColor(this.tab === i ? C_PRIMARY : Color.Transparent)
            .onClick(() => { this.tab = i })
        }, (t: string, i: number) => i.toString())
      }.width('100%').backgroundColor(C_CARD)

      if (this.tab === 0) {
        if (this.myPostList.length === 0) {
          Column() { Text('暂无发布').fontSize(F_BODY).fontColor(C_TEXT3).margin({ top: 60 }) }.width('100%').layoutWeight(1)
        } else {
          List() { ForEach(this.myPostList, (p: Post) => {
              ListItem() { Row() { Column() { Text(p.title).fontSize(F_BODY).fontColor(C_TEXT1).maxLines(1).width('100%'); Text(p.likes + '赞 · ' + p.collects + '收藏').fontSize(F_CAPT).fontColor(C_TEXT3).margin({ top: 2 }) }.layoutWeight(1).alignItems(HorizontalAlign.Start); Text('❤️').fontSize(20) }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD }).onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: p.id } }) }) }
            }, (p: Post) => p.id)
          }.layoutWeight(1).width('100%')
        }
      } else if (this.tab === 1) {
        if (this.likedList.length === 0) {
          Column() { Text('暂无喜欢').fontSize(F_BODY).fontColor(C_TEXT3).margin({ top: 60 }) }.width('100%').layoutWeight(1)
        } else {
          List() { ForEach(this.likedList, (p: Post) => {
              ListItem() { Row() { Text('❤️').fontSize(16).margin({ right: S_MD }); Text(p.title).fontSize(F_BODY).fontColor(C_TEXT1).layoutWeight(1).maxLines(1); Text(p.user.displayName).fontSize(F_CAPT).fontColor(C_TEXT3) }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD }).onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: p.id } }) }) }
            }, (p: Post) => p.id)
          }.layoutWeight(1).width('100%')
        }
      } else {
        if (this.collectedList.length === 0) {
          Column() { Text('暂无收藏').fontSize(F_BODY).fontColor(C_TEXT3).margin({ top: 60 }) }.width('100%').layoutWeight(1)
        } else {
          List() { ForEach(this.collectedList, (p: Post) => {
              ListItem() { Row() { Text('⭐').fontSize(16).margin({ right: S_MD }); Text(p.title).fontSize(F_BODY).fontColor(C_TEXT1).layoutWeight(1).maxLines(1); Text(p.user.displayName).fontSize(F_CAPT).fontColor(C_TEXT3) }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD }).onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: p.id } }) }) }
            }, (p: Post) => p.id)
          }.layoutWeight(1).width('100%')
        }
      }

      Row() {
        Text('设置').fontSize(F_SM).fontColor(C_TEXT2).onClick(() => { router.pushUrl({ url: 'pages/SettingsPage' }) })
        Text('收藏').fontSize(F_SM).fontColor(C_TEXT2).margin({ left: S_2XL }).onClick(() => { router.pushUrl({ url: 'pages/CollectionPage' }) })
      }.width('100%').padding({ left: S_LG, top: S_SM, bottom: S_SM }).backgroundColor(C_CARD)
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
