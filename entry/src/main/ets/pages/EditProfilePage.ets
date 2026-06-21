import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_BORDER,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_MD, F_SM, F_BODY, F_LG } from '../common/Constants'
import { CURRENT_USER } from '../common/MockData'
import router from '@ohos.router'
import { promptAction } from '@kit.ArkUI'

@Entry @Component export struct EditProfilePage {
  @State name: string = CURRENT_USER.displayName
  @State bio: string = CURRENT_USER.bio
  @State username: string = CURRENT_USER.username

  save(): void {
    CURRENT_USER.displayName = this.name
    CURRENT_USER.bio = this.bio
    CURRENT_USER.username = this.username
    promptAction.showToast({ message: '保存成功', duration: 1500 })
    router.back()
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left')).width(24).height(24).fillColor(C_TEXT1).onClick(() => { router.back() })
        Text('编辑资料').fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('保存').fontSize(F_BODY).fontColor(C_PRIMARY).fontWeight(FontWeight.Bold).onClick(() => { this.save() })
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      Column() {
        Circle({ width: 80, height: 80 }).fill('#E3F2FD')
        Text('更换头像').fontSize(F_SM).fontColor(C_PRIMARY).margin({ top: S_MD })
      }.width('100%').padding(S_XL).alignItems(HorizontalAlign.Center)

      Column() {
        Text('昵称').fontSize(F_SM).fontColor(C_TEXT2).margin({ bottom: S_SM }).width('100%')
        TextInput({ text: this.name }).fontColor(C_TEXT1).fontSize(F_BODY).backgroundColor(C_BG).borderRadius(R_MD)
          .height(44).padding({ left: S_LG }).width('100%').onChange((v: string) => { this.name = v })
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_LG })

      Column() {
        Text('用户名').fontSize(F_SM).fontColor(C_TEXT2).margin({ bottom: S_SM }).width('100%')
        TextInput({ text: this.username }).fontColor(C_TEXT1).fontSize(F_BODY).backgroundColor(C_BG).borderRadius(R_MD)
          .height(44).padding({ left: S_LG }).width('100%').onChange((v: string) => { this.username = v })
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_LG })

      Column() {
        Text('简介').fontSize(F_SM).fontColor(C_TEXT2).margin({ bottom: S_SM }).width('100%')
        TextArea({ text: this.bio }).fontColor(C_TEXT1).fontSize(F_BODY).backgroundColor(C_BG).borderRadius(R_MD)
          .height(100).padding({ left: S_LG, top: S_MD }).width('100%').onChange((v: string) => { this.bio = v })
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_LG })
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
