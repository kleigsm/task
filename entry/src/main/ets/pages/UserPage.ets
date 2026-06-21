import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, S_XS, S_SM, S_MD, S_LG, S_2XL, F_CAPT, F_SM, F_BODY, F_LG } from '../common/Constants'
import { Post } from '../common/Models'
import { MOCK_POSTS, MOCK_USERS } from '../common/MockData'
import router from '@ohos.router'

@Component export struct UserPage {
  @State user = MOCK_USERS[0]
  private userPosts: Post[] = MOCK_POSTS.filter(p => p.user.id === (router.getParams() as Record<string,Object>)?.['userId'] || 'u1')

  aboutToAppear(): void {
    let p = router.getParams() as Record<string, Object>
    if (p && p['userId']) {
      let u = MOCK_USERS.find(x => x.id === (p['userId'] as string))
      if (u) this.user = u
    }
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left')).width(24).height(24).fillColor(C_TEXT1).onClick(() => { router.back() })
        Text(this.user.displayName).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(24)
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      Column() {
        Circle({ width: 72, height: 72 }).fill('#E3F2FD')
        Text(this.user.displayName).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).margin({ top: S_MD })
        Text('@' + this.user.username + ' · Lv.' + this.user.level).fontSize(F_SM).fontColor(C_TEXT3)
        Text(this.user.bio).fontSize(F_BODY).fontColor(C_TEXT2).margin({ top: S_SM }).textAlign(TextAlign.Center).width('80%')
        Row() {
          Column() { Text(this.user.followers.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('粉丝').fontSize(F_CAPT).fontColor(C_TEXT3) }
          Column() { Text(this.user.following.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('关注').fontSize(F_CAPT).fontColor(C_TEXT3) }.margin({ left: S_2XL }) }
          Column() { Text(this.user.postCount.toString()).fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold); Text('作品').fontSize(F_CAPT).fontColor(C_TEXT3) }.margin({ left: S_2XL }) }
        }.width('100%').margin({ top: S_MD })
        Row() {
          Button('+ 关注').fontSize(F_BODY).fontColor('#FFFFFF').backgroundColor(C_PRIMARY).borderRadius(20).height(36).width('60%')
        }.margin({ top: S_MD })
      }.width('100%').padding(S_LG).backgroundColor(C_CARD)

      List() {
        ForEach(this.userPosts, (p: Post) => {
          ListItem() {
            Row() {
              Column() {
                Text(p.title).fontSize(F_BODY).fontColor(C_TEXT1).maxLines(1).width('100%')
                Text(p.likes + '赞 · ' + p.collects + '收藏').fontSize(F_CAPT).fontColor(C_TEXT3)
              }.layoutWeight(1).alignItems(HorizontalAlign.Start)
              Text('❤️').fontSize(20)
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
            .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: p.id } }) })
          }
        }, (p: Post) => p.id)
      }.layoutWeight(1).width('100%')
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
