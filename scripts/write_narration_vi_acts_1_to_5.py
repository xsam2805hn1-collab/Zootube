#!/usr/bin/env python3
"""Writes verbatim spoken Vietnamese documentary narration scripts for Acts I through V (15 parts, Bienac narrative style)."""

import os

NARR_VI_DIR = "/Users/hoangminhduc/Downloads/Youtube/projects/02-forever-chemicals/narration_vi"
os.makedirs(NARR_VI_DIR, exist_ok=True)

SCRIPTS_VI_1_TO_5 = {
    "act01_p1": """Mùa thu năm 1997, tại phòng thí nghiệm môi trường của tập đoàn 3M ở thành phố Saint Paul, bang Minnesota, một nữ nhà hóa học phân tích trẻ tuổi tên là Kris Hansen được giao một nhiệm vụ nghe qua tưởng chừng hết sức bình thường. Với chiếc máy khối phổ sắc ký lỏng siêu nhạy vừa được lắp đặt, cô cần đo nồng độ vi lượng của một hợp chất hóa học tổng hợp có mạch tám nguyên tử carbon bên trong máu người.

Bất kỳ ai làm việc trong phòng thí nghiệm đều hiểu bước đầu tiên của mọi phép đo chính xác. Trước khi tìm dấu vết chất độc, bạn bắt buộc phải có một mẫu đối chứng trắng. Một ống huyết thanh máu người hoàn toàn sạch, chứa không phần tỷ hóa chất đó, để làm mốc chuẩn không trên màn hình.

Kris Hansen đặt mua một lô huyết thanh máu người tổng hợp từ nhà cung cấp sinh phẩm thương mại, bơm một giọt vào máy và chờ đợi. Ngay tại vị trí đáng lẽ đường đồ thị phải nằm phẳng lặng, một đỉnh nhọn màu đỏ vọt thẳng lên. Khối lượng phân tử bốn trăm chín mươi chín. Đó là P-F-O-S, hoạt chất cốt lõi tạo nên khả năng chống bám bẩn thần kỳ của bình xịt vải Scotchgard và bọt chữa cháy quân sự do chính 3M sản xuất.

Nghĩ rằng dụng cụ thủy tinh trong phòng thí nghiệm của mình bị nhiễm bẩn từ không khí trong tòa nhà 3M, Hansen đổ bỏ toàn bộ mẫu, rửa sạch từng ống hút bằng dung môi tinh khiết và chạy thử bằng nước cất. Mẫu nước cất hiện lên phẳng phiu tuyệt đối. Chỉ có máu người là phát tín hiệu.

Bối rối, cô đặt mua máu hiến tặng tươi từ các ngân hàng máu Chữ Thập Đỏ trải dài khắp sáu tiểu bang khác nhau của nước Mỹ. Từ các đô thị công nghiệp sầm uất, những thị trấn nông thôn yên bình, vùng ven biển cho tới thung lũng miền núi. Không sót một ống nào, tất cả đều vọt lên cùng một đỉnh hóa chất nhân tạo giống hệt nhau.""",

    "act01_p2": """Lúc này, sự tò mò đã chuyển thành nỗi bất an thực sự. Kris Hansen cùng các đồng nghiệp mở rộng phạm vi tìm kiếm ra khỏi biên giới nước Mỹ. Họ xét nghiệm máu từ châu Âu, châu Á và những trạm y tế hẻo lánh cách xa nhà máy hóa chất hàng trăm dặm. Mọi mẫu máu người hiện đại đều mang trong mình phân tử ấy.

Họ quay sang thế giới hoang dã, hy vọng thiên nhiên ở tận cùng Trái Đất sẽ cho họ một mẫu máu sạch. Họ kiểm tra đại bàng đầu trắng quanh Ngũ Đại Hồ. Gấu Bắc Cực săn mồi trên những tảng băng trôi. Và cả những chú chim hải âu non vừa nở trên các đảo san hô giữa Thái Bình Dương, cách ống khói công nghiệp gần nhất hơn ba nghìn cây số. Từng con chim, từng con gấu Bắc Cực, từng con hải cẩu đều mang những chuỗi carbon-fluorine nhân tạo đang chảy trong huyết quản.

Tuyệt vọng trong việc chứng minh cỗ máy của mình không bị hỏng, nhóm của Hansen đã lần tìm ra một kho báu y học bị lãng quên. Sâu trong hầm đông lạnh của chính phủ Mỹ vẫn còn lưu giữ những ống huyết thanh được lấy từ các tân binh Lục quân Hoa Kỳ bước vào trại huấn luyện trước Chiến tranh Triều Tiên giai đoạn 1948 đến 1951 — tức là ngay trước khi hóa chất fluorocarbon được sản xuất đại trà cho người tiêu dùng.

Khi Hansen bơm giọt máu năm 1950 ấy vào máy khối phổ, đường kẻ trên màn hình nằm ngang bất động. Không phần tỷ. Hoàn toàn tinh khiết.

Khoảnh khắc đó, ý nghĩa thực sự của dữ liệu hiện ra lạnh sống lưng. Chỉ trong chưa đầy nửa thế kỷ, không qua bất kỳ cuộc bỏ phiếu công khai nào, không một nhãn cảnh báo, nền công nghiệp hiện đại đã âm thầm viết lại thành phần hóa học trong máu của chín mươi chín phần trăm nhân loại trên hành tinh này.""",

    "act01_p3": """Làm thế nào một phân tử do con người chế tạo trong vài khu nhà máy lại có thể thoát ra ngoài và chinh phục toàn bộ sinh quyển, từ cá voi dưới đáy đại dương cho tới máu cuống rốn của những đứa trẻ vừa chào đời?

Câu trả lời nằm ở ô số chín trên bảng tuần hoàn hóa học. Nguyên tố Fluorine.

Fluorine là nguyên tố có độ âm điện lớn nhất trong vũ trụ, đạt ba phẩy chín mươi tám trên thang Pauling. Nó hút các hạt electron về phía mình mãnh liệt hơn bất kỳ nguyên tử nào khác. Khi bạn gắn trực tiếp fluorine vào một chuỗi nguyên tử carbon, lực hút điện tử mạnh đến mức liên kết giữa chúng mang thêm đặc tính ion, kéo hai hạt nhân xích lại cực gần và khóa chặt lấy nhau như một chiếc ê-tô từ trường.

Để bẻ gãy một liên kết đơn carbon-carbon thông thường, tự nhiên cần khoảng ba trăm bốn mươi bảy kilojoule trên mỗi mol. Liên kết carbon-hydro cần bốn trăm mười ba. Nhưng một liên kết đơn carbon-fluorine đòi hỏi tới năm trăm bốn mươi bốn kilojoule trên mỗi mol. Đó là liên kết đơn cộng hóa trị bền vững nhất trong toàn bộ ngành hóa học hữu cơ.

Đáng gờm hơn nữa, khi bạn bọc quanh xương sống tám nguyên tử carbon bằng mười lăm hoặc mười bảy nguyên tử fluorine, các quả cầu fluorine xoắn lại thành một lớp áo giáp điện tích âm dày đặc che kín lõi carbon bên trong. Nước không thể hòa tan chiếc đuôi ấy. Dầu mỡ không thể thấm qua. Lửa không thể thiêu cháy. Tia cực tím mặt trời không thể bẻ gãy. Và suốt ba phẩy tám tỷ năm tiến hóa của sự sống trên Trái Đất, chưa từng có một loài vi khuẩn, nấm hay enzyme gan nào tiến hóa được bộ kìm phân tử đủ sức tiêu hóa một chuỗi perfluorocarbon.

Một khi con người rèn ra chúng, chúng gần như bất tử. Và như hàng trăm nghìn trang hồ sơ mật sau này phơi bày, những tập đoàn tạo ra chúng đã biết rõ chúng gây ra điều gì cho cơ thể sống suốt bốn mươi năm trước khi thế giới kịp biết tên chúng.""",

    "act02_p1": """Câu chuyện về những hóa chất vĩnh cửu không bắt đầu từ một âm mưu đen tối, mà bắt đầu từ một nhà hóa học trẻ hai mươi bảy tuổi, một thùng đá khô và một bình thép bị cưa đôi vào sáng ngày mùng sáu tháng tư năm 1938.

Tại phòng thí nghiệm Jackson của tập đoàn DuPont ở bang New Jersey, tiến sĩ trẻ Roy Plunkett cùng kỹ thuật viên Jack Rebok đang tìm cách chế tạo một loại khí làm lạnh mới không độc hại cho tủ lạnh gia đình. Plunkett đã tổng hợp khoảng bốn mươi lăm kilôgam một loại khí hiếm mang tên tetrafluoroethylene — gồm hai nguyên tử carbon nối đôi, kẹp giữa bốn nguyên tử fluorine — rồi bảo quản các bình thép nén áp suất cao trong đá khô ở âm bảy mươi tám độ C qua đêm.

Sáng thứ Tư hôm đó, Rebok đặt một bình khí lên bàn cân cơ học, nối ống dẫn vào buồng phản ứng rồi vặn mở van đồng. Không có gì thoát ra. Không một tiếng xì nhỏ nhất. Rebok gõ nhẹ vào đồng hồ đo áp suất: kim chỉ vạch không, báo hiệu bình trống rỗng.

Thế nhưng khi Plunkett nhìn xuống mặt cân quả tạ bên dưới, bình thép vẫn nặng nguyên vẹn như tối hôm trước lúc còn đầy ắp khí nén. Bằng cách nào đó, toàn bộ lượng khí đã biến mất mà không hề thoát ra khỏi bình.

Tháo hẳn cụm van đầu bình ra, Plunkett luồn một sợi dây thép cứng xuống cổ bình và chạm phải một khối đặc quánh bên trong. Bất chấp quy tắc an toàn đối với bình chịu áp lực, anh và Rebok khiêng thẳng chiếc bình thép sang xưởng cơ khí, kẹp chặt lên bàn ê-tô rồi dùng cưa sắt cưa đứt đôi vỏ thép.""",

    "act02_p2": """Bám chặt quanh thành thép bên trong là một lớp bột màu trắng phấn, mịn như sáp nến. Dưới áp suất cực lớn và nhiệt độ lạnh sâu, chính lớp sắt ở vỏ bình đã vô tình đóng vai trò chất xúc tác, bẻ mở liên kết đôi của các phân tử khí khiến chúng tự nối đuôi nhau thành những chuỗi khổng lồ dài hàng trăm nghìn mắt xích carbon-fluorine lặp lại: polytetrafluoroethylene, viết tắt là P-T-F-E.

Plunkett lập tức đem thứ bột trắng kỳ lạ ấy thử thách với mọi hóa chất tàn bạo nhất trong phòng thí nghiệm DuPont. Axit sunfuric đặc nóng không làm nó sứt mẻ. Axit nitric bốc khói trôi tuột khỏi bề mặt. Dung dịch xút sôi sùng sục không để lại dấu vết. Mỏ hàn điện không làm nó chảy nhão. Và khi xoa giữa hai đầu ngón tay, hệ số ma sát tĩnh của nó còn trơn hơn cả băng ướt trượt trên băng ướt. Hầu như không một vật chất nào trên đời có thể dính vào nó, và cũng không thứ gì phá hủy nổi nó.

Dẫu vậy, ban lãnh đạo DuPont ban đầu chỉ cất phát minh này vào ngăn kéo. Chi phí tổng hợp polymer chứa fluorine năm 1939 đắt đỏ khủng khiếp và cực kỳ dễ nổ, chưa có bất kỳ thị trường dân dụng nào gánh nổi giá thành ấy.

Cho đến ba năm sau, Thế chiến thứ hai va chạm trực diện với vật lý hạt nhân.

Năm 1942, các kỹ sư đứng đầu Dự án tuyệt mật Manhattan đối mặt với một bài toán sinh tử có nguy cơ làm tê liệt chương trình bom nguyên tử của nước Mỹ. Quặng uranium tự nhiên chỉ chứa chưa đầy không phẩy bảy phần trăm đồng vị phân hạch Uranium-235; hơn chín mươi chín phần trăm còn lại là Uranium-238 nặng hơn đôi chút. Vì hai đồng vị này phản ứng hóa học giống hệt nhau, cách duy nhất để tách chúng ở quy mô công nghiệp là biến uranium thành chất khí rồi ép qua hàng nghìn màng lọc siêu nhỏ.""",

    "act02_p3": """Để biến kim loại uranium rắn thành chất khí ở nhiệt độ vừa phải, các nhà hóa học của Dự án Manhattan cho nó phản ứng với khí fluorine nguyên chất tạo thành khí uranium hexafluoride. Nhưng đây lại là một cơn ác mộng kỹ thuật. Uranium hexafluoride là một trong những chất ăn mòn hung hãn nhất mà khoa học từng biết tới. Ngay khoảnh khắc chạm vào gioăng cao su, phớt da, van kim loại hay dầu mỡ bôi trơn gốc dầu mỏ bên trong máy bơm chân không tốc độ cao, nó lập tức ăn thủng mối nối hoặc kích nổ dữ dội.

Tại thung lũng Oak Ridge, bang Tennessee, Công binh Hoa Kỳ đang gấp rút dựng lên nhà máy khuếch tán khí K-25 — một pháo đài hình chữ U khổng lồ dài gần một cây số, rộng bốn mươi bốn mẫu Anh dưới một mái nhà duy nhất, chằng chịt hàng nghìn dặm đường ống chân không. Không có vật liệu làm kín chống ăn mòn, toàn bộ tổ hợp K-25 không bao giờ giữ nổi áp suất.

Tin tức đến tai Tướng Leslie Groves rằng DuPont đang nắm giữ một loại polymer bí mật mà ngay cả fluorine nguyên chất cũng không thể tấn công, bởi mọi nguyên tử carbon của nó đã bão hòa fluorine từ trước. Quân đội Mỹ lập tức trưng dụng toàn bộ sản lượng của DuPont dưới mật danh tuyệt mật: Đồ của Joe. Được bọc lên hàng vạn gioăng đệm và van bơm tại Oak Ridge, P-T-F-E đã kìm giữ dòng khí uranium hexafluoride suốt ngày đêm, mở đường làm giàu uranium cho quả bom nguyên tử đầu tiên.

Năm 1945, DuPont đăng ký thương hiệu dân sự cho vật liệu này dưới cái tên Teflon. Cùng thời điểm ấy tại bang Minnesota, tập đoàn 3M vừa mua lại bản quyền công nghệ fluor hóa điện hóa của giáo sư Joseph Simons — cho phép 3M sản xuất hàng loạt những người anh em tám carbon tan được trong nước của Teflon, chuẩn bị bước vào mọi căn bếp và mọi dòng sông trên đất Mỹ.""",

    "act03_p1": """Khi hòa bình lập lại sau năm 1945, DuPont nhìn thấy một mỏ vàng khổng lồ mang tên Teflon. Năm 1951, tập đoàn mở dây chuyền sản xuất fluoropolymer thương mại tại tổ hợp nhà máy Washington Works nằm ngay bên bờ sông Ohio, cách thị trấn Parkersburg, bang Tây Virginia bảy dặm về phía tây nam.

Để sản xuất lớp phủ Teflon mịn và đồng đều, các kỹ sư DuPont không thể trùng hợp khí khô trong bồn kín vì phản ứng tỏa nhiệt cực mạnh, rất dễ phát nổ dây chuyền. Thay vào đó, họ phải khuấy các hạt polymer đang lớn dần lơ lửng bên trong những bồn nước khổng lồ. Và vì bản thân Teflon đẩy nước cực mạnh, họ bắt buộc phải dùng một loại xà phòng nhân tạo đặc biệt — một chất hoạt động bề mặt có chiếc đuôi bọc fluorine để ôm chặt hạt Teflon, còn cái đầu mang điện tích để tan mượt mà trong nước.

DuPont đặt mua từng thùng phuy loại xà phòng tổng hợp ấy từ tập đoàn 3M. Tên hóa học đầy đủ của nó là ammonium perfluorooctanoate, hay axit P-F-O-A. Bên trong cổng nhà máy Parkersburg, các kỹ sư gọi tắt chuỗi tám nguyên tử carbon này bằng một mật danh ngắn gọn: C-tám.

Ngay từ năm 1951, 3M đã gửi kèm khuyến cáo kỹ thuật nhắc DuPont rằng chất thải lỏng C-tám cần được đốt hủy chuyên dụng hoặc gửi về cơ sở thu hồi hóa chất — tuyệt đối không được xả thẳng ra sông suối tự nhiên.

Thế nhưng ngoài xã hội, hóa học fluorocarbon đang tỏa sáng như một phép màu của thế kỷ hai mươi. Năm 1954 tại Paris, kỹ sư người Pháp Marc Grégoire thử bôi lớp phủ Teflon lên cần câu cá để dây cước khỏi rối. Đứng nhìn chồng trong bếp, bà Colette vợ ông buột miệng hỏi một câu làm thay đổi lịch sử nội trợ thế giới: nếu không thứ gì dính được vào nó, sao anh không phủ nó lên chảo nhôm rán trứng của em? Hai năm sau, họ sáng lập hãng Tefal, bán hơn một triệu chiếc chảo chống dính mỗi năm khắp châu Âu trước khi cơn sốt chảo Happy Pan càn quét các siêu thị Mỹ vào năm 1961.""",

    "act03_p2": """Gần như cùng lúc ấy tại Minnesota, nữ nhà hóa học Patsy Sherman của 3M tình cờ để ý thấy một giọt nhũ tương fluorochemical đánh đổ lên chiếc giày vải trắng của trợ lý phòng thí nghiệm không tài nào bị vấy bẩn — đẩy bật cả cà phê, dầu máy, xà phòng lẫn dung môi. Đến năm 1956, 3M biến hóa chất P-F-O-S thành thương hiệu chống thấm Scotchgard, phủ lên hàng triệu bộ ghế sofa, thảm trải sàn, áo mưa và hộp giấy đựng đồ ăn nhanh.

Những điều tốt đẹp hơn cho cuộc sống tốt đẹp hơn nhờ hóa học — khẩu hiệu trứ danh của DuPont vang lên trên khắp màn ảnh truyền hình. Thế nhưng đằng sau cánh cửa đóng kín của các phòng độc chất học nội bộ, hồi chuông báo động đầu tiên đã bắt đầu reo.

Ngay từ năm 1950, các thử nghiệm trên chuột của 3M đã ghi nhận hợp chất perfluorocarbon lưu lại bất thường trong máu động vật. Năm 1956, các nhà nghiên cứu tại Đại học Stanford chứng minh chúng bám chặt trực tiếp vào protein trong huyết tương máu người.

Rồi năm 1961 đến tại chính Phòng thí nghiệm Độc chất học Haskell của DuPont ở bang Delaware. Trưởng bộ phận độc chất học của DuPont, bà Dorothy Hood, thử nghiệm C-tám trên chuột và thỏ, phát hiện lá gan của chúng phình to bất thường ngay cả ở liều phơi nhiễm thấp. Bà viết một biên bản cảnh báo nội bộ khẳng định rõ ràng: C-tám có độc tính và phải được thao tác với sự cẩn trọng cao độ.

Ngay trong phân xưởng Washington Works, nhiều công nhân đứng máy cũng liên tục gục ngã với cơn sốt bốn mươi độ C, rét run bần bật và tức ngực dữ dội — hội chứng mà thợ nhà máy gọi là cơn run Teflon, còn y văn gọi là sốt khói polymer. Khi DuPont lặng lẽ rắc bụi Teflon siêu mịn vào điếu thuốc lá và thử đun nóng chảo trong buồng kín, họ nhận ra ở nhiệt độ trên hai trăm sáu mươi đến ba trăm độ C, lớp phủ giải phóng luồng khói hạt siêu mịn có thể giết chết chim cảnh chỉ trong vài phút. Không một phát hiện nào trong số đó được phép làm chậm guồng quay lợi nhuận.""",

    "act03_p3": """Rồi vào ngày hai mươi chín tháng bảy năm 1967, một thảm họa quân sự ngoài khơi vịnh Bắc Bộ đã đẩy tốc độ phát tán hóa chất vĩnh cửu ra toàn cầu lên gấp bội.

Trên boong tàu sân bay siêu hạng U.S.S. Forrestal của Hải quân Mỹ, một xung điện bất ngờ kích hoạt quả tên lửa Zuni gắn dưới cánh máy bay phóng vọt sang dàn tiêm kích đang nạp đầy nhiên liệu phía đối diện. Chỉ trong vài giây, hàng loạt thùng dầu phản lực vỡ tung thành biển lửa kích nổ chuỗi bom ngàn cân, xé toạc mặt boong thép và cướp đi sinh mạng của một trăm ba mươi tư thủy thủ.

Ám ảnh trước cảnh nhiên liệu phản lực bốc cháy dữ dội cuốn trôi mọi loại nước và bọt chữa cháy truyền thống, Phòng Nghiên cứu Hải quân Hoa Kỳ cùng tập đoàn 3M lập tức triển khai đại trà một vũ khí dập lửa mới: bọt tạo màng nước A-Triple-F.

Nhờ chứa hoạt chất P-F-O-S và các chất hoạt động bề mặt fluorocarbon, bọt A-Triple-F hoạt động như một tấm chăn lỏng kỳ diệu. Ngay khi phun lên biển lửa xăng máy bay, các phân tử chứa fluorine lướt nhanh trên bề mặt dầu đang cháy, dệt thành một lớp màng siêu mỏng khóa chặt hơi nhiên liệu và dập tắt đám cháy phản lực chỉ trong chưa đầy ba mươi giây.

Nó đã cứu sống vô số phi công. Chẳng bao lâu sau, Bộ Quốc phòng Mỹ và các cơ quan hàng không dân dụng bắt buộc trang bị bọt A-Triple-F tại hàng trăm căn cứ không quân, quân cảng, trường huấn luyện cứu hỏa và sân bay quốc tế trên khắp thế giới.

Chỉ có điều, không một ai nói cho những người lính cứu hỏa vẫn lội ngập đầu gối trong lớp bọt trắng xóa mỗi tuần rằng từng giọt bọt trôi xuống cống thoát nước sân bay ấy sẽ thấm nguyên vẹn qua lòng đất, đầu độc các túi nước ngầm nuôi sống hàng trăm thị trấn xung quanh suốt nhiều thế kỷ về sau.""",

    "act04_p1": """Đến giữa thập niên 1970, làn sóng vô hình ấy đã lặng lẽ ngấm vào mạch máu của người dân thường — và một cuộc điện thoại duy nhất suýt chút nữa đã phanh phui toàn bộ bí mật sớm hơn hai mươi lăm năm.

Năm 1975, hai nhà nghiên cứu độc lập là tiến sĩ Donald Taves tại Đại học Rochester và nhà nghiên cứu nha khoa Warren Guy đang khảo sát cách ion fluoride ngừa sâu răng di chuyển trong máu người. Khi phân tích mẫu máu gộp mua từ năm ngân hàng máu tại Mỹ bằng cộng hưởng từ hạt nhân, họ sững sờ phát hiện ra một tín hiệu thứ hai hoàn toàn xa lạ: bên cạnh khoáng chất fluoride tự nhiên còn có một dạng fluorine hữu cơ gắn chặt vào mạch carbon nhân tạo.

Đoán rằng hợp chất lạ này bắt nguồn từ các sản phẩm tiêu dùng phổ biến như bình xịt chống thấm Scotchgard, hai nhà khoa học nhấc điện thoại gọi thẳng cho phòng nghiên cứu của 3M, ngây thơ hỏi xem liệu các chuyên gia 3M có biết chất fluorine hữu cơ bí ẩn trong ngân hàng máu nước Mỹ là gì hay không.

Đầu dây bên kia, các nhà khoa học 3M giả vờ hoàn toàn không biết gì rồi cúp máy.

Nhưng ngay lập tức, ban lãnh đạo 3M mở một cuộc kiểm tra tối mật. Năm 1976, phòng thí nghiệm của chính 3M tự mua máu từ ngân hàng máu công cộng về đo, xác nhận hóa chất trong huyết quản người dân Mỹ chính là P-F-O-S và P-F-O-A của hãng, đồng thời xét nghiệm máu công nhân nhà máy Chemolite của 3M — phát hiện nồng độ cao gấp một nghìn lần người bình thường. 3M không bao giờ gọi lại cho Taves và Guy. Khi hai học giả công bố bài báo đặt giả thuyết dè dặt, 3M giữ im lặng tuyệt đối.

Và ngay cả khi Quốc hội Mỹ thông qua Đạo luật Kiểm soát Chất độc hại năm 1976 — với Điều tám E buộc mọi hãng hóa chất phải báo cáo ngay lập tức cho Cơ quan Bảo vệ Môi trường E-P-A bất kỳ bằng chứng nào đe dọa nghiêm trọng sức khỏe con người — cả 3M lẫn DuPont đều khóa chặt hồ sơ máu vào tủ sắt.""",

    "act04_p2": """Năm 1978, Giám đốc Y tế của DuPont là bác sĩ Bruce Karrh âm thầm rà soát kết quả xét nghiệm máu của công nhân nhà máy Washington Works gần Parkersburg, xác nhận C-tám đang tích tụ đậm đặc trong máu người lao động kèm theo chỉ số men gan bất thường. Một năm sau, DuPont tổng hợp một báo cáo mật về thí nghiệm trên chó và khỉ, ghi nhận tổn thương gan nghiêm trọng và tỷ lệ tử vong một trăm phần trăm ở khỉ khi nhiễm liều cao. Một lần nữa, không một trang giấy nào được gửi tới E-P-A hay thông báo cho chính những người công nhân đang đứng máy mỗi ngày.

Rồi tháng ba năm 1981 ập đến.

Tập đoàn 3M khẩn cấp thông báo cho DuPont kết quả nghiên cứu quái thai học vừa hoàn tất trên chuột: chuột mẹ mang thai tiếp xúc với C-tám sinh ra chuột con bị dị tật mắt bẩm sinh nghiêm trọng. Vì C-tám đi xuyên qua nhau thai động vật có vú, bộ phận y tế của DuPont lặng lẽ rút hồ sơ thai sản của tám nữ công nhân vừa mang thai trong thời gian làm việc tại phân xưởng Teflon của nhà máy Washington Works.

Một trong tám người mẹ ấy là chị Sue Bailey. Trong ba tháng đầu thai kỳ năm 1980, Sue làm việc ngay cạnh các bồn khuấy sủi bọt và đường ống tràn dung dịch C-tám. Ngày mười sáu tháng một năm 1981, chị sinh hạ bé trai William, tên thân mật ở nhà là Bucky.

Cậu bé Bucky Bailey chào đời chỉ với một bên lỗ mũi, mí mắt biến dạng răng cưa và đồng tử mắt khuyết lệch hình lỗ khóa mà các bác sĩ sản khoa chưa từng gặp bao giờ — buộc cậu bé phải trải qua hàng chục ca phẫu thuật tái tạo gương mặt đầy đau đớn suốt tuổi thơ.

Chỉ tính riêng bảy ca sinh được ghi nhận trong nhóm nữ công nhân phân xưởng Teflon ấy, có tới hai đứa trẻ — gần ba mươi phần trăm — mang dị tật mắt và ống lệ trùng khớp một cách rùng rợn với thí nghiệm trên chuột của 3M.""",

    "act04_p3": """Đứng trước bằng chứng bằng xương bằng thịt là những đứa trẻ sơ sinh mang đúng dị tật mắt như chuột thí nghiệm, ban lãnh đạo DuPont đã đưa ra một chuỗi quyết định lạnh lùng vào mùa xuân năm 1981.

Tháng tư năm đó, nhà máy đột ngột điều chuyển toàn bộ lao động nữ còn khả năng sinh nở ra khỏi khu vực tiếp xúc C-tám. Khi chị Sue Bailey rụt rè hỏi bác sĩ công ty rằng liệu dị tật trên gương mặt con trai mình có liên quan gì tới hóa chất chị hít thở ở phân xưởng Teflon hay không, câu trả lời chị nhận được là không có bất kỳ mối liên hệ nào. Ngay sau đó, DuPont âm thầm đình chỉ chương trình theo dõi thai sản công nhân, gạch bỏ chi tiết dị tật ở trẻ sơ sinh khỏi thông báo gửi lại cho 3M, và giấu nhẹm toàn bộ tập hồ sơ khỏi cơ quan quản lý liên bang.

Ba năm sau, năm 1984, các kỹ sư DuPont bắt đầu lo ngại rằng bụi C-tám từ ống khói cao và nước rỉ từ các hồ chứa bùn không lót đáy đã thấm ra ngoài hàng rào nhà máy, xâm nhập nguồn nước sinh hoạt của dân cư. DuPont cử nhân viên mặc thường phục bí mật đi phà sang thị trấn Little Hocking bang Ohio bên kia sông, và dọc theo quốc lộ tới thị trấn Lubeck bang Tây Virginia, ghé vào các trạm xăng và cửa hàng tạp hóa xin hứng nhờ nước máy vào các bình nhựa mang về đo.

Kết quả phân tích khiến cả phòng thí nghiệm nín lặng: nước máy người dân đang uống chứa từ một phẩy năm đến ba phẩy năm mươi lăm phần tỷ C-tám — cao gấp hơn ba lần ngưỡng an toàn nội bộ tối mật một phần tỷ do chính DuPont tự đặt ra.

Ngày hai mươi hai tháng năm năm 1984, các giám đốc cấp cao, luật sư và chuyên gia độc chất họp kín tại tổng hành dinh DuPont ở Wilmington, bang Delaware. Biên bản cuộc họp ghi rõ: lắp hệ thống lọc cắt giảm khí thải bị đánh giá là không hấp dẫn về mặt kinh tế, bởi Teflon đang mang về hàng trăm triệu đô la lợi nhuận mỗi năm. Vậy là DuPont giữ im lặng tuyệt đối với người dân — rồi tăng gấp đôi công suất, đổ hơn bảy nghìn một trăm tấn bùn thải C-tám xuống sông Ohio, các hố đất trần và một khe núi rậm rạp nằm ngay phía thượng nguồn trang trại bò của người nông dân Wilbur Tennant.""",

    "act05_p1": """Nếu bạn lái xe năm dặm rời khỏi thị trấn Parkersburg vào thập niên 1980, men theo những con đường đồi quanh co rợp bóng sồi trắng, bạn sẽ bắt gặp thung lũng cỏ xanh mướt nằm dọc con suối Dry Run. Mảnh đất yên bình ấy là cơ ngơi của Wilbur Earl Tennant và các anh em trai — những người nông dân miền núi Tây Virginia đời thứ tư đã tự tay gây dựng nên trang trại chăn nuôi đàn bò thịt Hereford mặt trắng hiền lành bằng mồ hôi và đôi bàn tay chai sần.

Đầu thập niên 1980, nhân viên thu mua đất của DuPont tìm đến gõ cửa nhà Wilbur hỏi mua một hẻm núi khuất nằm ngay phía thượng nguồn đồng cỏ của ông. Wilbur thẳng thừng từ chối. Ông không bao giờ tin tưởng việc đặt bãi chôn lấp hóa chất cạnh dòng nước sống.

Thế nhưng người em trai của ông là Jim Tennant lúc ấy đang làm công nhân ngay trong nhà máy Washington Works của DuPont, mang trong mình căn bệnh mãn tính nặng nề và kiệt quệ tiền thuốc thang cho gia đình. Đại diện DuPont cam đoan với Jim và cơ quan cấp phép tiểu bang rằng khu khe núi rộng sáu mươi sáu mẫu Anh ấy sẽ chỉ dùng làm bãi đổ phế thải xây dựng không nguy hại như gạch vỡ, sắt vụn và rác văn phòng. Cực chẳng đã, Jim đành ký bán sáu mươi sáu mẫu đất.

DuPont đặt tên khu đất là Bãi chôn lấp Dry Run và mở cửa vào năm 1984. Gần như ngay lập tức, từng đoàn xe bồn từ nhà máy Washington Works nối đuôi nhau bò lên đồi — chở theo không phải gạch vụn vô hại, mà là bảy nghìn một trăm tấn bùn hóa chất đặc quánh ngậm đầy C-tám. Xe ủi san lấp lớp bùn độc trực tiếp xuống các rãnh đất không lót đáy, nằm ngay phía trên đường cống thoát nước ngầm chảy thẳng ra suối Dry Run — chính dòng suối mát lành mà đàn bò của Wilbur Tennant vẫn cúi đầu uống nước mỗi buổi chiều.""",

    "act05_p2": """Ban đầu, những biến đổi dọc con suối Dry Run diễn ra khá âm thầm. Một mùi hăng hắc kỳ lạ phảng phất trong làn sương sớm. Sau mỗi cơn mưa rào, những tảng bọt trắng xóa đặc quánh như xà phòng cao tới hơn nửa mét ứ đọng sau các thân cây đổ ngang suối, không tài nào tan biến hay trôi đi.

Chẳng bao lâu sau, Wilbur nhận ra khu rừng quanh suối rơi vào sự tĩnh lặng chết chóc. Không còn bóng dáng đàn cá nhỏ bơi lội nơi nước nông. Xác ếch nhái, thỏ rừng và cả những con hươu đuôi trắng nằm cứng đờ dọc bờ bùn với vệt máu rỉ ra từ mũi.

Rồi tai ương ập thẳng xuống đàn bò Hereford của ông.

Dù đồng cỏ vẫn xanh tốt ngập đầu gối và kho cỏ khô luôn đầy ắp, đàn bò của Wilbur cứ thế trơ khốc xương sườn, lông rụng loang lổ từng mảng. Mùa xuân đến, những con bê non chào đời đã chết cứng trên nền bùn lạnh với phần đầu sưng biến dạng và đôi mắt đục ngầu màu xanh xám — gợi nhắc một cách rợn người tới tập hồ sơ dị tật mắt trẻ sơ sinh năm 1981 đang nằm im trong tủ khóa của DuPont cách đó mười dặm. Bò trưởng thành nổi những khối u khổng lồ, tiêu chảy phân đen triền miên, còn hàm răng chuyển sang màu đen kịt như than rồi mủn vỡ tận chân lợi vì nhiễm độc fluorine cấp độ nặng.

Đau đớn nhất đối với một người cả đời gắn bó với gia súc: những con bò mẹ hiền lành vốn quen ăn từ tay ông bỗng nhiên mù lòa và hoảng loạn, điên cuồng húc tung hàng rào dây thép gai lao thẳng vào đầu xe tải của chủ trước khi đổ gục xuống lòng suối. Hết con này đến con khác, Wilbur phải dùng máy kéo kéo xác một trăm năm mươi ba con bò — và cuối cùng là gần hai trăm tám mươi con — xuống những hố chôn tập thể đào dọc trang trại.""",

    "act05_p3": """Wilbur Tennant đã gõ mọi cánh cửa công lý mà một công dân bình thường được dạy là phải đặt niềm tin. Ông gọi cho tất cả bác sĩ thú y quanh hạt Wood. Ngay khoảnh khắc nghe nhắc tới cái tên DuPont, họ lập tức từ chối lái xe tới trang trại hoặc lắc đầu không dám ký biên bản mổ khám nghiệm.

Parkersburg là hình mẫu điển hình của một thị trấn sống nhờ một tập đoàn. DuPont trả lương cao nhất tiểu bang cho hàng nghìn lao động trụ cột. DuPont xây khu điều trị bệnh viện, tài trợ sân vận động trường trung học, nuôi các giải bóng chày thiếu niên và ngồi cùng bàn tiệc với thẩm phán lẫn thống đốc bang. Đối đầu với DuPont tại Parkersburg đồng nghĩa với tự sát về sự nghiệp.

Hoàn toàn đơn độc, người nông dân sáu mươi tuổi lái xe vào thị trấn mua một chiếc máy quay băng từ V-H-S cồng kềnh của thập niên chín mươi. Giữa bãi bùn lạnh buốt, với đôi bàn tay run lên vì uất ức, Wilbur tự cầm dao mổ phanh xác những con bò vừa chết ngay trước ống kính, dí sát máy quay vào túi mật xanh lè như ngọc bích, lá gan đen sẫm và những khối u dị dạng, vừa quay vừa nghẹn ngào thu âm thẳng vào cuốn băng: hãy nhìn xem DuPont đang làm gì với đàn bò của tôi; một người dân nghèo chẳng có lấy một cơ hội nào ở bang Tây Virginia này.

Khi Wilbur ép được Sở Bảo vệ Môi trường Tây Virginia mở cuộc thanh tra, giới chức tiểu bang lại bắt tay với DuPont lập ra hội đồng sáu bác sĩ thú y — một nửa do chính DuPont chọn. Không hề xét nghiệm tìm C-tám dưới bãi rác Dry Run, hội đồng công bố báo cáo chính thức đổ toàn bộ lỗi lên đầu Wilbur Tennant — vu khống người chăn nuôi cả đời lành nghề đã tự bỏ đói đàn bò của mình vì thiếu dinh dưỡng và ký sinh trùng.

Khánh kiệt, bị sỉ nhục và bắt đầu ho ra máu bởi khối ung thư đang lớn dần trong lồng ngực, Wilbur chỉ còn lại một tia hy vọng cuối cùng: người hàng xóm tên Alma White có đứa cháu nội làm luật sư môi trường bên kia biên giới bang ở thành phố Cincinnati."""
}


def main():
    total = 0
    for key in sorted(SCRIPTS_VI_1_TO_5.keys()):
        text = SCRIPTS_VI_1_TO_5[key].strip() + "\n"
        words = len(text.split())
        total += words
        path = os.path.join(NARR_VI_DIR, key + ".txt")
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
        print("Wrote VI %s.txt (%d syllables/words)" % (key, words))
    print("--- Total VI Acts I-V words: %d ---" % total)


if __name__ == "__main__":
    main()
