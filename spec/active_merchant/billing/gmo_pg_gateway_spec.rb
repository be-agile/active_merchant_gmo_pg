# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ActiveMerchant::Billing::GmoPgGateway do
  let(:gateway) do
    described_class.new(
      shop_id: 'test_shop_id',
      shop_pass: 'test_shop_pass',
      site_id: 'test_site_id',
      site_pass: 'test_site_pass',
      test: true
    )
  end

  describe '#initialize' do
    context '必須パラメータが全て提供された場合' do
      it 'ゲートウェイが正常に初期化される' do
        expect(gateway).to be_a(described_class)
      end
    end

    context '必須パラメータが不足している場合' do
      it 'ArgumentErrorが発生する' do
        expect do
          described_class.new(shop_id: 'test_shop_id')
        end.to raise_error(ArgumentError)
      end
    end
  end

  describe 'クラス定数' do
    it '正しいテストURLが設定されている' do
      expect(described_class.test_url).to eq('https://pt01.mul-pay.jp')
    end

    it '正しい本番URLが設定されている' do
      expect(described_class.live_url).to eq('https://p01.mul-pay.jp')
    end

    it 'サポート国が日本のみである' do
      expect(described_class.supported_countries).to eq([ 'JP' ])
    end

    it 'デフォルト通貨が日本円である' do
      expect(described_class.default_currency).to eq('JPY')
    end

    it 'サポートされるカードタイプが正しく設定されている' do
      expect(described_class.supported_cardtypes).to include(:visa, :master, :american_express, :jcb, :diners_club)
    end
  end

  describe '#store' do
    it '新規会員とカードの登録をシミュレートする' do
      expect(gateway).to respond_to(:store)
    end
  end

  describe '#unstore' do
    it 'カードの削除をシミュレートする' do
      expect(gateway).to respond_to(:unstore)
    end
  end

  describe '#authorize' do
    it 'オーソリ処理をシミュレートする' do
      expect(gateway).to respond_to(:authorize)
    end
  end

  describe '#purchase' do
    it '即時売上処理をシミュレートする' do
      expect(gateway).to respond_to(:purchase)
    end
  end

  describe '#capture' do
    it '売上計上処理をシミュレートする' do
      expect(gateway).to respond_to(:capture)
    end
  end

  describe '#void' do
    it '取消処理をシミュレートする' do
      expect(gateway).to respond_to(:void)
    end
  end

  describe '#amount' do
    context '金額を整数に変換する' do
      it '2000円をそのまま2000として返す' do
        expect(gateway.send(:amount, 2000)).to eq(2000)
      end

      it '100円をそのまま100として返す' do
        expect(gateway.send(:amount, 100)).to eq(100)
      end

      it '1円をそのまま1として返す' do
        expect(gateway.send(:amount, 1)).to eq(1)
      end

      it '0円をそのまま0として返す' do
        expect(gateway.send(:amount, 0)).to eq(0)
      end

      it '小数を整数に変換する（150.5 -> 150）' do
        expect(gateway.send(:amount, 150.5)).to eq(150)
      end

      it '小数を整数に変換する（149.9 -> 149）' do
        expect(gateway.send(:amount, 149.9)).to eq(149)
      end
    end
  end

  describe '#extract_error_code' do
    context 'C系エラーコードの場合' do
      it '42C010000からC01を抽出する' do
        expect(gateway.send(:extract_error_code, '42C010000')).to eq('C01')
      end

      it '42C030000からC03を抽出する' do
        expect(gateway.send(:extract_error_code, '42C030000')).to eq('C03')
      end
    end

    context 'G系エラーコードの場合' do
      it '42G020000からG02を抽出する' do
        expect(gateway.send(:extract_error_code, '42G020000')).to eq('G02')
      end

      it '42G440000からG44を抽出する' do
        expect(gateway.send(:extract_error_code, '42G440000')).to eq('G44')
      end

      it '42G650000からG65を抽出する' do
        expect(gateway.send(:extract_error_code, '42G650000')).to eq('G65')
      end
    end

    context 'E系エラーコードの場合' do
      it 'E01010001からE01を抽出する' do
        expect(gateway.send(:extract_error_code, 'E01010001')).to eq('E01')
      end

      it 'E01390002からE01を抽出する' do
        expect(gateway.send(:extract_error_code, 'E01390002')).to eq('E01')
      end
    end

    context 'M系エラーコードの場合' do
      it 'M01002001からM01を抽出する' do
        expect(gateway.send(:extract_error_code, 'M01002001')).to eq('M01')
      end
    end

    context '未対応のフォーマットの場合' do
      it '元のコードをそのまま返す' do
        expect(gateway.send(:extract_error_code, 'UNKNOWN123')).to eq('UNKNOWN123')
      end
    end

    context 'nilの場合' do
      it 'nilを返す' do
        expect(gateway.send(:extract_error_code, nil)).to be_nil
      end
    end
  end

  describe '#parse_error_message' do
    let(:error_with_42g020000) do
      error = double('GMO::Payment::APIError')
      allow(error).to receive(:respond_to?).with(:error_info).and_return(true)
      allow(error).to receive_messages(message: 'エラーが発生しました', error_info: { 'ErrInfo' => '42G020000' })
      error
    end

    let(:error_with_42c010000) do
      error = double('GMO::Payment::APIError')
      allow(error).to receive(:respond_to?).with(:error_info).and_return(true)
      allow(error).to receive_messages(message: 'エラーが発生しました', error_info: { 'ErrInfo' => '42C010000' })
      error
    end

    let(:error_with_e01) do
      error = double('GMO::Payment::APIError')
      allow(error).to receive(:respond_to?).with(:error_info).and_return(true)
      allow(error).to receive_messages(message: 'エラーが発生しました', error_info: { 'ErrInfo' => 'E01010001' })
      error
    end

    let(:error_without_error_info) do
      error = double('GMO::Payment::APIError')
      allow(error).to receive(:message).and_return('元のエラーメッセージ')
      allow(error).to receive(:respond_to?).with(:error_info).and_return(false)
      error
    end

    context 'G系エラーコードの場合' do
      it '42G020000から日本語エラーメッセージを抽出する' do
        result = gateway.send(:parse_error_message, error_with_42g020000)
        # gmo gemのエラーメッセージが返されることを確認
        expect(result).not_to eq('エラーが発生しました')
        expect(result).to be_a(String)
        expect(result.length).to be > 10
      end
    end

    context 'C系エラーコードの場合' do
      it '42C010000から日本語エラーメッセージを抽出する' do
        result = gateway.send(:parse_error_message, error_with_42c010000)
        # gmo gemのエラーメッセージが返されることを確認
        expect(result).not_to eq('エラーが発生しました')
        expect(result).to be_a(String)
        expect(result.length).to be > 10
      end
    end

    context 'E系エラーコードの場合' do
      it 'E01010001から日本語エラーメッセージを抽出する' do
        result = gateway.send(:parse_error_message, error_with_e01)
        # gmo gemのエラーメッセージが返されることを確認
        expect(result).not_to eq('エラーが発生しました')
        expect(result).to be_a(String)
        expect(result.length).to be > 5
      end
    end

    context 'error_infoがない場合' do
      it '元のエラーメッセージを返す' do
        result = gateway.send(:parse_error_message, error_without_error_info)
        expect(result).to eq('元のエラーメッセージ')
      end
    end
  end

  describe '#secure_tran2' do
    let(:access_id) { 'test_access_id_123' }
    let(:access_pass) { 'test_access_pass_456' }
    let(:order_id) { 'R824189000-POKG7GYM' }
    let(:shop_client) { gateway.instance_variable_get(:@shop_client) }

    context '3DS2.0認証後の決済が成功した場合' do
      it '成功レスポンスとauthorizationを返す' do
        api_response = {
          'OrderID' => order_id,
          'Forward' => '2a99662',
          'Method' => '1',
          'PayTimes' => '',
          'Approve' => '0123456',
          'TranID' => 'test_tran_id',
          'TranDate' => '20251203120000',
          'CheckString' => 'abc123def456'
        }

        allow(shop_client).to receive(:secure_tran_2)
          .with(access_id: access_id, access_pass: access_pass)
          .and_return(api_response)

        response = gateway.secure_tran2(access_id, access_pass)

        expect(response).to be_success
        expect(response.message).to eq('3DS2.0認証後の決済に成功しました')
        # authorizationが"access_id|access_pass|order_id"の形式で返されることを確認
        expect(response.authorization).to eq("#{access_id}|#{access_pass}|#{order_id}")
        expect(response.params['OrderID']).to eq(order_id)
        expect(response.params['TranID']).to eq('test_tran_id')
      end
    end

    context 'GMO-PG APIエラーが発生した場合' do
      it 'エラーレスポンスを返す' do
        error = GMO::Payment::APIError.new({})
        allow(error).to receive_messages(respond_to?: true, message: 'エラーが発生しました', error_info: { 'ErrInfo' => 'E01010001' })

        allow(shop_client).to receive(:secure_tran_2)
          .with(access_id: access_id, access_pass: access_pass)
          .and_raise(error)

        response = gateway.secure_tran2(access_id, access_pass)

        expect(response).not_to be_success
        expect(response.authorization).to be_nil
      end
    end
  end

  describe '#update_amount' do
    let(:authorization) { 'access_id_123|access_pass_456|order_789' }
    let(:shop_client) { gateway.instance_variable_get(:@shop_client) }

    context '金額変更が成功した場合' do
      it '成功レスポンスを返す' do
        api_response = {
          'AccessID' => 'access_id_123',
          'Forward' => '2a99662',
          'Approve' => '0123456',
          'TranID' => '789',
          'TranDate' => '20251203015959'
        }

        allow(shop_client).to receive(:post_request)
          .with('ChangeTran.idPass', hash_including(
            shop_id: 'test_shop_id',
            shop_pass: 'test_shop_pass',
            access_id: 'access_id_123',
            access_pass: 'access_pass_456',
            job_cd: 'CAPTURE',
            amount: 500
          ))
          .and_return(api_response)

        response = gateway.update_amount(500, authorization)

        expect(response).to be_success
        expect(response.message).to eq('金額変更に成功しました')
      end
    end

    context 'job_cdがAUTHの場合' do
      it '正しいjob_cdでAPIを呼び出す' do
        api_response = {
          'AccessID' => 'access_id_123',
          'Forward' => '2a99662',
          'Approve' => '0123456',
          'TranID' => '789',
          'TranDate' => '20251203015959'
        }

        allow(shop_client).to receive(:post_request)
          .with('ChangeTran.idPass', hash_including(job_cd: 'AUTH'))
          .and_return(api_response)

        response = gateway.update_amount(500, authorization, job_cd: 'AUTH')

        expect(response).to be_success
      end
    end

    context 'taxオプションが指定された場合' do
      it 'taxパラメータを含めてAPIを呼び出す' do
        api_response = {
          'AccessID' => 'access_id_123',
          'Forward' => '2a99662',
          'Approve' => '0123456',
          'TranID' => '789',
          'TranDate' => '20251203015959'
        }

        allow(shop_client).to receive(:post_request)
          .with('ChangeTran.idPass', hash_including(tax: 50))
          .and_return(api_response)

        response = gateway.update_amount(500, authorization, tax: 50)

        expect(response).to be_success
      end
    end

    context '無効な認証情報の場合' do
      it 'エラーレスポンスを返す' do
        response = gateway.update_amount(500, nil)

        expect(response).not_to be_success
        expect(response.message).to eq('無効な認証情報です')
      end
    end

    context 'GMO-PG APIエラーが発生した場合' do
      it 'エラーレスポンスを返す' do
        error = GMO::Payment::APIError.new({})
        allow(error).to receive(:message).and_return('エラーが発生しました')

        allow(shop_client).to receive(:post_request)
          .with('ChangeTran.idPass', anything)
          .and_raise(error)

        response = gateway.update_amount(500, authorization)

        expect(response).not_to be_success
      end
    end
  end
end
