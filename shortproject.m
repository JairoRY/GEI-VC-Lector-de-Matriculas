% Jairo El Yazidi Ríos i Oriol Gavin Gauxachs
% Short project

close all
%a = dir('I:\vc\VC SP QT 2022\day_color(small sample)\*.jpg');
a = dir('D:\baldu\Documents\GEI\Q7\VC\VC SP QT 2022\day_color(small sample)\*.jpg');
sample1 = imbinarize(rgb2gray(imread('Greek-License-Plate-Font-2004.jpg')));
sample2 = imbinarize(rgb2gray(imread('Greek-License-Plate-Font-old.jpg')));
hogs2004 = extractHOGFromSample(sample1);
chars2004 = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0', ...
             'A', 'B', 'E', 'H', 'I', 'K', 'M', 'N', 'P', 'T', 'X', 'Y', 'Z'];
hogsOld = extractHOGFromSample(sample2);
charsOld = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0', ...
            'A', 'B', 'E', 'H', 'I', 'K', 'M', 'N', 'P', 'O', 'T', 'X', 'Y', 'Z'];

% El path absolut on es troben les imatges varia depenent de l'ordinador on
% s'executi, cal canviar-lo perquè funcioni
nf = size(a);
for i = 1:nf
    % Llegir la imatge
    filename = horzcat(a(i).folder,'/',a(i).name);
    I = imread(filename);

    % Preprocessar la imatge
    bw1 = preprocessImage(I);
    
    % Localitzar la matrícula en la imatge
    mat = localizePlate(bw1, I, i);

    if ~isequal(size(mat),[1 1])
        % Extreure els caràcters de la matrícula
        characters = extractChars(mat);
        
        plateString = '';
        numChars = length(characters);
        for j=1:numChars
            % Reconèixer els caràcters identificats
            [recognized2004, dist2004] = OCR(characters{j}, hogs2004, chars2004, j);
            [recognizedOld, distOld] = OCR(characters{j}, hogsOld, charsOld, j);
            if dist2004 < distOld
                plateString = [plateString, recognized2004];
            else
                plateString = [plateString, recognizedOld];
            end
        end
        % Mostrar la matrícula reconeguda
        disp(['Matrícula ', num2str(i), ': ', plateString]);
    end
    pause
end

% --------------------------------------------
% A PARTIR D'AQUÍ SÓN DECLARACIONS DE FUNCIONS
% --------------------------------------------

function im = preprocessImage(img)
    im = rgb2gray(img);
    im = imbinarize(im,"adaptive","ForegroundPolarity","dark");
    ee = strel('disk',1);
    im = imerode(im,ee);
end

function matricula = localizePlate(img, orig, index)
    % Computar les propietats dels components connexos
    stats = regionprops('table',img,'BoundingBox');
    imshow(orig);

    % Inicialitzar la matrícula
    matricula = ones(1);
    
    % Iterar sobre les propietats de les regions
    [fil, ~] = size(stats);
    for i = 1:fil
        % Comprovar si la regió és una matrícula
        if checkIfPlate(stats(i,1), img, orig, index)
            % Actualitzar la matrícula
            mat = stats(i,1).Variables;
            inix = ceil(mat(1));
            fix = floor(mat(1) + mat(3));
            iniy = ceil(mat(2));
            fiy = floor(mat(2) + mat(4));
            matricula = orig(iniy:fiy, inix:fix, :);
            figure, imshow(matricula);
            break;
        end
    end
end

function isaPlate = checkIfPlate(props, img, orig, index)
    isaPlate = false;

    minH = 22;
    maxH = 63;
    minW = 87;
    maxW = 308;
    numMinH = 13;
    numMaxH = 42;
    numMinW = 2;
    numMaxW = 25;
    minChars = 5;
    maxChars = 9;

    vars = props.Variables;
    X_coord = vars(1);
    Y_coord = vars(2);
    width = vars(3);
    height = vars(4);
    % Primer filtre: Mides mínimes i màximes
    if ((width <= maxW && width >= minW && height <= maxH && height >= minH) || height == 51)
        inix = ceil(X_coord);
        fix = floor(X_coord + width);
        iniy = ceil(Y_coord);
        fiy = floor(Y_coord + height);
        [~, n] = bwlabel(~img(iniy:fiy, inix:fix));
        % Segon filtre: Components connexos mínims
        if (n > 6)
            suborig = orig(iniy:fiy, inix:fix, :);
            subim = imbinarize(rgb2gray(suborig));
            stats = regionprops('table',~subim,'BoundingBox');
            numBB = 0;
            [fil, ~] = size(stats);
            for i=1:fil
                aux = stats(i,1).Variables;
                if (aux(3) <= aux(4) && aux(3) <= numMaxW && aux(3) >= numMinW && aux(4) <= numMaxH && aux(4) >= numMinH)
                    numBB = numBB + 1;
                end
            end
            % Tercer filtre: Nombre de caràcters mínim i màxim
            if (numBB >= minChars && numBB <= maxChars && ((index ~= 48 && index ~= 61) || height < 60))
                isaPlate = true;
            end
        end
    end
end

function characters = extractChars(img)
    grayImg = rgb2gray(img);
    mat = imbinarize(grayImg);
    stats = regionprops('table',~mat,'BoundingBox');
    [fil, ~] = size(stats);

    % Inicialitzar els caràcters
    characters = {};
    hold on
    [~, col] = size(mat);
    for i=1:fil
        props = stats(i,1).Variables;
        if checkIfChar(props, col)
            % Dibuixar la capsa contenidora del caràcter
            rectangle('Position',props,'EdgeColor','r')

            % Extreure el caràcter de la imatge
            character = imcrop(grayImg, stats(i,1).BoundingBox);
            
            % Redimensionar la imatge del caràcter
            character = imresize(character, [30, 18]);
            
            % Guardar la imatge del caràcter
            nextElem = length(characters) + 1;
            characters{nextElem} = character;
        end
    end
    drawnow
end

function isaChar = checkIfChar(props, right)
    numMinH = 13;
    numMaxH = 42;
    numMinW = 2;
    numMaxW = 25;
    
    X_coord = props(1);
    width = props(3);
    height = props(4);
    % Primer filtre: Mides mínimes i màximes
    if (width <= height && width <= numMaxW && width >= numMinW && height <= numMaxH && height >= numMinH)
        % Segon filtre: No massa a prop dels laterals
        if (X_coord > 3 && X_coord + width < right - 1)
            isaChar = true;
        else
            isaChar = false;
        end
    else
        isaChar = false;
    end
end

function charsHOG = extractHOGFromSample(img)
    % Extreure les regions de tots els caràcters de la plantilla
    st = regionprops('table',~img,'BoundingBox');
    [f, ~] = size(st);
    charsHOG = cell(f,1);
    % Iterar sobre tots els caràcters de la plantilla
    for i=1:f
        vec = st(i,1);
        coord = vec.Variables;
        charinix = ceil(coord(1));
        charfix = floor(coord(1) + coord(3));
        chariniy = ceil(coord(2));
        charfiy = floor(coord(2) + coord(4));
        subchar = img(chariniy:charfiy, charinix:charfix);
        subchar = imresize(subchar, [30, 18]);
        % Extreure el HOG i guardar-lo
        [hogZ, ~] = extractHOGFeatures(subchar,'CellSize',[4 4]);
        charsHOG{i} = hogZ;
    end
end

function [recognized, minDist] = OCR(c, hogs, templateChars, index)
    ini = 1;
    numTemp = length(hogs);
    % Extreure el HOG del caràcter a reconèixer
    [hogC, ~] = extractHOGFeatures(c,'CellSize',[4 4]);
    minDist = Inf;
    recognized = '';
    % Forçar que sigui una lletra o un número si cal
    if index <= 1
        ini = 11;
    elseif index >= 4
        numTemp = 10;
    end
    for j=ini:numTemp
        % Calcular la distància euclidiana entre els HOG
        distance = norm(hogC - hogs{j});
        % Actualitzar la distància mínima i el caràcter reconegut
        if distance < minDist
            minDist = distance;
            recognized = templateChars(j);
        end
    end
end