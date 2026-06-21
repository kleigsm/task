import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY,
  S_SM, S_MD, S_LG, S_2XL, F_CAPT, F_SM, F_BODY, F_LG } from '../common/Constants'
import { Post, User } from '../common/Models'
import { MOCK_POSTS, MOCK_USERS } from '../common/MockData'
import router from '@ohos.router'
import { promptAction } from '@kit.ArkUI'

@Entry @Component
export struct UserPage {
  @State currentUser: User = MOCK_USERS[0]
  private userPosts: Post[] = []

  aboutToAppear(): void {
    let params = router.getParams() as Record<string, Object>
    let uid: string = ''
    if (params && params['userId']) {
      uid = params['userId'] as string
    } else {
      uid = 'u1'
    }
    let u = MOCK_USERS.find((x: User) => x.id === uid)
    if (u) {
      this.currentUser = u
    }
    this.userPosts = MOCK_POSTS.filter((p: Post) => p.user.id === uid)
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left')).width(24).height(24).fillColor(C_TEXT1).onClick(() => { router.back() })
        Text(this.currentUser.displayName).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(24)
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      Column() {
        Circle({ width: 72, height: 72 }).fill('#E3F2FD')
        Text(this.currentUser.displayName).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).margin({ top: S_MD })
        Text('@' + this.currentUser.username + ' · Lv.' + this.currentUser.level).fontSize(F_SM).fontColor(C_TEXT3)
        Text(this.currentUser.bio).fontSize(F_BODY).fontColor(C_TEXT2).margin({ top: S_SM }).textAlign(TextAlign.Center).width('80%')
        Row() {
          Column() { Text(this.currentUser.followers.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('粉丝').fontSize(F_CAPT).fontColor(C_TEXT3) }
          Column() { Text(this.currentUser.following.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('关注').fontSize(F_CAPT).fontColor(C_TEXT3) }.margin({ left: S_2XL })
          Column() { Text(this.currentUser.postCount.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('作品').fontSize(F_CAPT).fontColor(C_TEXT3) }.margin({ left: S_2XL })
        }.width('100%').margin({ top: S_MD })
        Button('+ 关注').fontSize(F_BODY).fontColor('#FFFFFF').backgroundColor(C_PRIMARY).borderRadius(20).height(36).width('60%').margin({ top: S_MD })
          .onClick(() => {
            promptAction.showToast({ message: '已关注 ' + this.currentUser.displayName + ' 🐕', duration: 1500 })
          })
      }.width('100%').padding(S_LG).backgroundColor(C_CARD)

      List() {
        ForEach(this.userPosts, (p: Post) => {
          ListItem() {
            Row() {
              Text(p.title).fontSize(F_BODY).fontColor(C_TEXT1).maxLines(1).layoutWeight(1)
              Text(p.likes.toString()).fontSize(F_CAPT).fontColor(C_TEXT3)
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
            .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: p.id } }) })
          }
        }, (p: Post) => p.id)
      }.layoutWeight(1).width('100%')
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
